
import 'package:adminplayzone/features/blocked_periods/domain/entities/blocked_period_entity.dart';

class BlockedPeriodModel extends BlockedPeriodEntity {
  const BlockedPeriodModel({
    super.id,
    required super.fieldId,
    required super.fieldName,
    required super.startDate,
    required super.endDate,
    required super.startTime,
    required super.endTime,
    required super.reason,
    super.repeatWeekdays,
  });

  factory BlockedPeriodModel.fromJson(Map<String, dynamic> json) {
    final fieldData = json['fields'];
    final weekdaysData = json['repeat_weekdays'];

    return BlockedPeriodModel(
      id: json['id'] == null
          ? null
          : int.parse(json['id'].toString()),
      fieldId: int.parse(json['field_id'].toString()),
      fieldName: fieldData is Map
          ? fieldData['name']?.toString() ?? 'ملعب غير معروف'
          : 'ملعب غير معروف',
      startDate: DateTime.parse(json['start_date'].toString()),
      endDate: DateTime.parse(json['end_date'].toString()),
      startTime: json['start_time'].toString(),
      endTime: json['end_time'].toString(),
      reason: json['reason']?.toString() ?? 'سبب آخر',
      repeatWeekdays: weekdaysData == null
          ? null
          : List<int>.from(
              (weekdaysData as List).map(
                (day) => int.parse(day.toString()),
              ),
            ),
    );
  }

Map<String, dynamic> toMap({required String createdBy}) {
  return {
    'field_id': fieldId,
    'created_by': createdBy,
    'start_date': _formatDate(startDate),
    'end_date': _formatDate(endDate),
    'start_time': startTime,
    'end_time': endTime,
    'reason': reason,
    'repeat_weekdays': repeatWeekdays,
  };
}


  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}
