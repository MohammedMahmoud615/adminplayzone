
import 'package:adminplayzone/features/blocked_periods/domain/entities/blocked_period_entity.dart';
import 'package:adminplayzone/features/blocked_periods/presentation/blocs/bloc/blocked_period_bloc.dart';
import 'package:adminplayzone/features/blocked_periods/presentation/blocs/bloc/blocked_period_event.dart';
import 'package:adminplayzone/features/blocked_periods/presentation/blocs/bloc/blocked_period_state.dart';
import 'package:adminplayzone/features/blocked_periods/presentation/widgets/add_blocked_period_sheet.dart';
import 'package:adminplayzone/features/blocked_periods/presentation/widgets/blocked_period_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class BlockedPeriodsPage extends StatelessWidget {
  const BlockedPeriodsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.instance<BlockedPeriodBloc>()
        ..add(const LoadBlockedPeriods()),
      child: const _BlockedPeriodsView(),
    );
  }
}

class _BlockedPeriodsView extends StatefulWidget {
  const _BlockedPeriodsView();

  @override
  State<_BlockedPeriodsView> createState() =>
      _BlockedPeriodsViewState();
}

class _BlockedPeriodsViewState extends State<_BlockedPeriodsView> {
  @override
  void initState() {
    super.initState();
  }

  String _friendlyError(String message) {
    final error = message.toLowerCase();

    if (error.contains('blocked_period_conflicts_with_booking')) {
      return 'لا يمكن تجميد هذه الفترة؛ يوجد حجز في أحد الأيام المحددة.';
    }

    if (error.contains('blocked_period_overlap')) {
      return 'توجد فترة تجميد أخرى متداخلة مع الفترة التي اخترتها.';
    }

    if (error.contains('42501') ||
        error.contains('row-level security') ||
        error.contains('permission denied')) {
      return 'ليس لديك صلاحية لتنفيذ هذه العملية.';
    }

    if (error.contains('network') ||
        error.contains('socketexception')) {
      return 'تعذر الاتصال بالإنترنت. تحقق من الاتصال وحاول مجددًا.';
    }

    return message.replaceFirst('Exception: ', '');
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }Future<void> _addPeriod(List<Map<String, dynamic>> fields) async {
  if (fields.isEmpty) {
    _showMessage('لا توجد ملاعب متاحة لإضافة فترة تجميد.');
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
  builder: (sheetContext) {
  return BlocProvider.value(
    value: context.read<BlockedPeriodBloc>(),
    child: AddBlockedPeriodSheet(
      fields: fields,
    
onSave: ({
  required int fieldId,
  required String fieldName,
  required DateTime startDate,
  required DateTime endDate,
  required TimeOfDay startTime,
  required TimeOfDay endTime,
  required String reason,
  required List<int>? repeatWeekdays,
}) async {
  // إنشاء كيان فترة التجميد
  final blockedPeriod = BlockedPeriodEntity(
    fieldId: fieldId,
    fieldName: fieldName,
    startDate: DateUtils.dateOnly(startDate),
    endDate: DateUtils.dateOnly(endDate),
    startTime: _formatTime(startTime),
    endTime: _formatTime(endTime),
    reason: reason.trim(),
    repeatWeekdays: repeatWeekdays,
  );

  // إرسال حدث الحفظ إلى BLoC
  context.read<BlockedPeriodBloc>().add(
    AddBlockedPeriod(blockedPeriod),
  );

  // إغلاق نافذة إضافة التجميد
  Navigator.pop(sheetContext);
},

    ),
  );
},
  );

  // استعادة حالة الصفحة بعد إغلاق نافذة التجميد.
  if (mounted) {
    context.read<BlockedPeriodBloc>().add(
          const LoadBlockedPeriods(),
        );
  }
}

  Future<void> _confirmDelete(BlockedPeriodEntity period) async {
    if (period.id == null) {
      _showMessage('تعذر حذف الفترة: رقم الفترة غير متوفر.',
          isError: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف فترة التجميد'),
          content: Text(
            'هل تريد حذف فترة التجميد الخاصة بملعب ${period.fieldName}؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    context.read<BlockedPeriodBloc>().add(
          DeleteBlockedPeriod(period.id!),
        );
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:00';
  }

  DateTime _combineDateAndTime(DateTime date, String time) {
    final parts = time.split(':');

    final hour = int.tryParse(parts[0]) ?? 0;
    final minute =
        parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final second =
        parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;

    return DateTime(
      date.year,
      date.month,
      date.day,
      hour,
      minute,
      second,
    );
  }

  String _repeatDescription(List<int>? weekdays) {
    if (weekdays == null || weekdays.isEmpty) {
      return 'جميع الأيام';
    }

    const names = {
      1: 'الاثنين',
      2: 'الثلاثاء',
      3: 'الأربعاء',
      4: 'الخميس',
      5: 'الجمعة',
      6: 'السبت',
      7: 'الأحد',
    };

    final selectedNames = weekdays
        .map((day) => names[day])
        .whereType<String>()
        .toList();

    return 'يتكرر: ${selectedNames.join('، ')}';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الحجوزات المجمدة'),
          centerTitle: true,
        ),
        floatingActionButton: BlocBuilder<
            BlockedPeriodBloc, BlockedPeriodState>(
          builder: (context, state) {
            final isLoading = state is BlockedPeriodLoading;

            return FloatingActionButton.extended(
              onPressed: isLoading
                  ? null
                  : () {
                      if (state is BlockedPeriodLoaded) {
                        _addPeriod(state.fields);
                      } else {
                        context.read<BlockedPeriodBloc>().add(
                              const LoadBlockedPeriods(),
                            );
                      }
                    },
              icon: const Icon(Icons.add),
              label: const Text('تجميد فترة'),
            );
          },
        ),
        body: BlocConsumer<BlockedPeriodBloc, BlockedPeriodState>(
          listener: (context, state) {
            if (state is BlockedPeriodLoaded &&
                state.message != null) {
              _showMessage(state.message!);
            }

            if (state is BlockedPeriodError) {
              _showMessage(
                _friendlyError(state.message),
                isError: true,
              );
            }
          },
          builder: (context, state) {
            if (state is BlockedPeriodInitial ||
                state is BlockedPeriodLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is BlockedPeriodError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _friendlyError(state.message),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () {
                          context.read<BlockedPeriodBloc>().add(
                                const LoadBlockedPeriods(),
                              );
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is BlockedPeriodLoaded) {
              if (state.periods.isEmpty) {
                return _buildEmptyState();
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<BlockedPeriodBloc>().add(
                        const LoadBlockedPeriods(),
                      );
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  itemCount: state.periods.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final period = state.periods[index];

                    final start = _combineDateAndTime(
                      period.startDate,
                      period.startTime,
                    );

                    final end = _combineDateAndTime(
                      period.endDate,
                      period.endTime,
                    );

                    final repeatText =
                        _repeatDescription(period.repeatWeekdays);

                    return BlockedPeriodCard(
  fieldName: period.fieldName,
  start: start,
  end: end,
  reason: '${period.reason} • $repeatText',
  onDelete: () => _confirmDelete(period),
);
                  },
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_busy_rounded,
              size: 72,
              color: Colors.grey.shade500,
            ),
            const SizedBox(height: 16),
            const Text(
              'لا توجد فترات مجمدة حاليًا',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'اضغط على زر تجميد فترة لتحديد الأوقات التي لن تكون متاحة للحجز.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
