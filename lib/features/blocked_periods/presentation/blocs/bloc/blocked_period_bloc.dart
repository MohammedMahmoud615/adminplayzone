
import 'package:adminplayzone/features/blocked_periods/domain/entities/blocked_period_entity.dart';
import 'package:adminplayzone/features/blocked_periods/domain/use_cases/add_blocked_period_use_case.dart';
import 'package:adminplayzone/features/blocked_periods/domain/use_cases/delete_blocked_period_use_case.dart';
import 'package:adminplayzone/features/blocked_periods/domain/use_cases/get_blocked_periods_use_case.dart';
import 'package:adminplayzone/features/blocked_periods/domain/use_cases/get_fields_use_case.dart';
import 'package:adminplayzone/features/blocked_periods/domain/use_cases/get_booked_slots_use_case.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocked_period_event.dart';
import 'blocked_period_state.dart';

class BlockedPeriodBloc
    extends Bloc<BlockedPeriodEvent, BlockedPeriodState> {
  final GetBlockedPeriodsUseCase getBlockedPeriodsUseCase;
  final GetFieldsUseCase getFieldsUseCase;
  final AddBlockedPeriodUseCase addBlockedPeriodUseCase;
  final DeleteBlockedPeriodUseCase deleteBlockedPeriodUseCase;
  final GetBookedSlotsUseCase getBookedSlotsUseCase;

  BlockedPeriodBloc({
    required this.getBlockedPeriodsUseCase,
    required this.getFieldsUseCase,
    required this.addBlockedPeriodUseCase,
    required this.deleteBlockedPeriodUseCase,
    required this.getBookedSlotsUseCase,
  }) : super(const BlockedPeriodInitial()) {
    on<LoadBlockedPeriods>(_onLoadBlockedPeriods);
    on<LoadBlockedFields>(_onLoadBlockedFields);
    on<AddBlockedPeriod>(_onAddBlockedPeriod);
    on<DeleteBlockedPeriod>(_onDeleteBlockedPeriod);
    on<LoadBookedSlots>(_onLoadBookedSlots);
  }

  List<BlockedPeriodEntity> _periods = [];
  List<Map<String, dynamic>> _fields = [];

  String _dateKey(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _onLoadBookedSlots(
    LoadBookedSlots event,
    Emitter<BlockedPeriodState> emit,
  ) async {
    final Map<String, List<Map<String, dynamic>>> results = {};

    try {
      for (final date in event.dates) {
        final result = await getBookedSlotsUseCase(
          event.fieldId,
          date,
        );

        final error = result.fold<String?>(
          (message) => message,
          (_) => null,
        );

        if (error != null) {
          emit(BlockedPeriodError(error));
          return;
        }

        final slots = result.getOrElse(() => []);

        results[_dateKey(date)] = slots;
      }

      emit(
        BlockedPeriodSlotsLoaded(
          fieldId: event.fieldId,
          bookedSlots: results,
        ),
      );
    } catch (e) {
      emit(BlockedPeriodError(e.toString()));
    }
  }

  Future<void> _onLoadBlockedPeriods(
    LoadBlockedPeriods event,
    Emitter<BlockedPeriodState> emit,
  ) async {
    emit(const BlockedPeriodLoading());

    final periodsResult = await getBlockedPeriodsUseCase();
    final fieldsResult = await getFieldsUseCase();

    String? errorMessage;

    periodsResult.fold(
      (error) => errorMessage = error,
      (periods) => _periods = periods,
    );

    fieldsResult.fold(
      (error) => errorMessage ??= error,
      (fields) => _fields = fields,
    );

    if (errorMessage != null) {
      emit(BlockedPeriodError(errorMessage!));
      return;
    }

    emit(
      BlockedPeriodLoaded(
        periods: _periods,
        fields: _fields,
      ),
    );
  }

  Future<void> _onLoadBlockedFields(
    LoadBlockedFields event,
    Emitter<BlockedPeriodState> emit,
  ) async {
    final result = await getFieldsUseCase();

    result.fold(
      (error) {
        emit(BlockedPeriodError(error));
      },
      (fields) {
        _fields = fields;

        emit(
          BlockedPeriodLoaded(
            periods: _periods,
            fields: _fields,
          ),
        );
      },
    );
  }

  Future<void> _onAddBlockedPeriod(
    AddBlockedPeriod event,
    Emitter<BlockedPeriodState> emit,
  ) async {
    emit(const BlockedPeriodLoading());

    final result = await addBlockedPeriodUseCase(event.blockedPeriod);

    await result.fold(
      (error) async {
        emit(BlockedPeriodError(error));
      },
      (_) async {
        final periodsResult = await getBlockedPeriodsUseCase();

        periodsResult.fold(
          (error) {
            emit(BlockedPeriodError(error));
          },
          (periods) {
            _periods = periods;

            emit(
              BlockedPeriodLoaded(
                periods: _periods,
                fields: _fields,
                message: 'تم تجميد الفترة بنجاح',
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onDeleteBlockedPeriod(
    DeleteBlockedPeriod event,
    Emitter<BlockedPeriodState> emit,
  ) async {
    emit(const BlockedPeriodLoading());

    final result = await deleteBlockedPeriodUseCase(id: event.id);

    await result.fold(
      (error) async {
        emit(BlockedPeriodError(error));
      },
      (_) async {
        final periodsResult = await getBlockedPeriodsUseCase();

        periodsResult.fold(
          (error) {
            emit(BlockedPeriodError(error));
          },
          (periods) {
            _periods = periods;

            emit(
              BlockedPeriodLoaded(
                periods: _periods,
                fields: _fields,
                message: 'تم حذف الفترة المجمدة بنجاح',
              ),
            );
          },
        );
      },
    );
  }
}
