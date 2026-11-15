
import 'package:equatable/equatable.dart';

class BlockedPeriodEntity extends Equatable {
  final int? id;
  final int fieldId;
  final String fieldName;
  final DateTime startDate;
  final DateTime endDate;
  final String startTime;
  final String endTime;
  final String reason;

  /// أرقام الأيام وفق ISO:
  /// الاثنين = 1، الثلاثاء = 2، الأربعاء = 3،
  /// الخميس = 4، الجمعة = 5، السبت = 6، الأحد = 7.
  ///
  /// null = جميع الأيام، للحفاظ على سلوك التجميدات القديمة.
  final List<int>? repeatWeekdays;

  const BlockedPeriodEntity({
    this.id,
    required this.fieldId,
    required this.fieldName,
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.reason,
    this.repeatWeekdays,
  });

  @override
  List<Object?> get props => [
        id,
        fieldId,
        fieldName,
        startDate,
        endDate,
        startTime,
        endTime,
        reason,
        repeatWeekdays,
      ];
}
