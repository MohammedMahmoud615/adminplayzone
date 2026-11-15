
import 'package:adminplayzone/features/blocked_periods/domain/entities/blocked_period_entity.dart';
import 'package:equatable/equatable.dart';

abstract class BlockedPeriodState extends Equatable {
  const BlockedPeriodState();

  @override
  List<Object?> get props => [];
}

/// الحالة الابتدائية
class BlockedPeriodInitial extends BlockedPeriodState {
  const BlockedPeriodInitial();
}

/// أثناء التحميل
class BlockedPeriodLoading extends BlockedPeriodState {
  const BlockedPeriodLoading();
}

/// بعد جلب الفترات والملاعب
class BlockedPeriodLoaded extends BlockedPeriodState {
  final List<BlockedPeriodEntity> periods;
  final List<Map<String, dynamic>> fields;
  final String? message;

  const BlockedPeriodLoaded({
    required this.periods,
    required this.fields,
    this.message,
  });

  @override
  List<Object?> get props => [periods, fields, message];
}

/// عند حدوث خطأ
class BlockedPeriodError extends BlockedPeriodState {
  final String message;

  const BlockedPeriodError(this.message);

  @override
  List<Object?> get props => [message];
}

/// بعد تحميل الأوقات المشغولة لجميع التواريخ
class BlockedPeriodSlotsLoaded extends BlockedPeriodState {
  final int fieldId;

  /// المفتاح هو التاريخ بصيغة yyyy-MM-dd
  final Map<String, List<Map<String, dynamic>>> bookedSlots;

  const BlockedPeriodSlotsLoaded({
    required this.fieldId,
    required this.bookedSlots,
  });

  @override
  List<Object?> get props => [fieldId, bookedSlots];
}