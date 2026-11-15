
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/blocked_period_model.dart';

class BlockedPeriodRemoteDataSource {
  final SupabaseClient supabase;

  BlockedPeriodRemoteDataSource({
    required this.supabase,
  });

  /// جلب جميع الفترات المجمدة مع اسم الملعب
  Future<List<BlockedPeriodModel>> getBlockedPeriods() async {
    final response = await supabase
        .from('blocked_periods')
        .select('*, fields(name)')
        .order('start_date', ascending: true)
        .order('start_time', ascending: true);

    return (response as List)
        .map(
          (item) => BlockedPeriodModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

Future<void> addBlockedPeriod(
  BlockedPeriodModel blockedPeriod,
) async {
  final user = supabase.auth.currentUser;

  if (user == null) {
    throw Exception('يجب تسجيل الدخول أولًا');
  }

  await supabase.from('blocked_periods').insert(
    blockedPeriod.toMap(createdBy: user.id),
  );
}

  /// حذف فترة مجمدة
  Future<void> deleteBlockedPeriod({
    required int id,
  }) async {
    await supabase
        .from('blocked_periods')
        .delete()
        .eq('id', id);
  }
Future<List<Map<String, dynamic>>> getFields() async {
  final response = await supabase
      .from('fields')
      .select(
        'id, name, opening_time, closing_time, working_days',
      )
      .eq('is_active', true)
      .order('name', ascending: true);

  return List<Map<String, dynamic>>.from(response);
}

  /// جلب الحجوزات والتجميدات لملعب في تاريخ محدد
Future<List<Map<String, dynamic>>> getBookedSlots({
  required int fieldId,
  required DateTime bookingDate,
}) async {
  final date =
      '${bookingDate.year}-'
      '${bookingDate.month.toString().padLeft(2, '0')}-'
      '${bookingDate.day.toString().padLeft(2, '0')}';

  final response = await supabase.rpc(
    'get_booked_slots',
    params: {
      'p_field_id': fieldId,
      'p_booking_date': date,
    },
  );

  return List<Map<String, dynamic>>.from(response);
}
}
