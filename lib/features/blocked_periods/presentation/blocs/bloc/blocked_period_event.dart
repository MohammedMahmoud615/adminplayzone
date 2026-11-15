
import 'package:adminplayzone/features/blocked_periods/domain/entities/blocked_period_entity.dart';
import 'package:equatable/equatable.dart';

abstract class BlockedPeriodEvent extends Equatable {
  const BlockedPeriodEvent();

  @override
  List<Object?> get props => [];
}

/// جلب الفترات المجمدة
class LoadBlockedPeriods extends BlockedPeriodEvent {
  const LoadBlockedPeriods();
}

/// جلب الملاعب النشطة
class LoadBlockedFields extends BlockedPeriodEvent {
  const LoadBlockedFields();
}

/// إضافة فترة مجمدة
class AddBlockedPeriod extends BlockedPeriodEvent {
  final BlockedPeriodEntity blockedPeriod;

  const AddBlockedPeriod(this.blockedPeriod);

  @override
  List<Object?> get props => [blockedPeriod];
}

/// حذف فترة مجمدة
class DeleteBlockedPeriod extends BlockedPeriodEvent {
  final int id;

  const DeleteBlockedPeriod(this.id);

  @override
  List<Object?> get props => [id];
}

/// جلب الأوقات المشغولة لمجموعة تواريخ
class LoadBookedSlots extends BlockedPeriodEvent {
  final int fieldId;
  final List<DateTime> dates;

  const LoadBookedSlots({
    required this.fieldId,
    required this.dates,
  });

  @override
  List<Object?> get props => [fieldId, dates];
}