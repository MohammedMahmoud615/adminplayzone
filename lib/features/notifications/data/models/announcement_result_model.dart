import '../../domain/entities/announcement_result.dart';

class AnnouncementResultModel extends AnnouncementResult {
  const AnnouncementResultModel({
    required super.recipientCount,
    required super.insertedCount,
  });

  factory AnnouncementResultModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return AnnouncementResultModel(
      recipientCount: (json['recipient_count'] as num).toInt(),
      insertedCount: (json['inserted_count'] as num).toInt(),
    );
  }
}