
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

abstract class NotificationRemoteDataSource {
  Future<Map<String, dynamic>> sendAnnouncement({
    required String title,
    required String body,
  });
}

class NotificationRemoteDataSourceImpl
    implements NotificationRemoteDataSource {
  final SupabaseClient supabase;
  final Uuid uuid;

  NotificationRemoteDataSourceImpl({
    required this.supabase,
    required this.uuid,
  });

  @override
  Future<Map<String, dynamic>> sendAnnouncement({
    required String title,
    required String body,
  }) async {
    final response = await supabase.rpc(
      'create_owner_announcement',
      params: {
        'p_announcement_id': uuid.v4(),
        'p_title': title.trim(),
        'p_body': body.trim(),
      },
    );

    if (response is! List || response.isEmpty) {
      throw const FormatException(
        'لم يتم إرجاع نتيجة من قاعدة البيانات',
      );
    }

    final result = response.first;

    if (result is! Map) {
      throw const FormatException(
        'صيغة البيانات المستلمة غير صحيحة',
      );
    }

    return Map<String, dynamic>.from(result);
  }
}
