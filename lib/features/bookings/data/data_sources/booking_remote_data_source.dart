import 'package:adminplayzone/features/bookings/data/models/booking_model.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class BookingRemoteDataSource {
  Future<List<BookingModel>> getBookings(String selected);
  Future<Unit> updateBookings(int BookingId);
  Future<List<BookingModel>> searchField(String query);
}

class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  final SupabaseClient supabase;

  BookingRemoteDataSourceImpl({required this.supabase});
@override
Future<List<BookingModel>> getBookings(String selected) async {
  var query = supabase.from('bookings').select('''
    *,
    fields:field_id(*),
    profiles:user_id(*)
  ''');

  if (selected.trim().isNotEmpty) {
    query = query.eq('status', selected.trim());
  }

  final result = await query
      .order('booking_date', ascending: false)
      .order('start_time', ascending: false);

  return result
      .map<BookingModel>((e) => BookingModel.fromJson(e))
      .toList();
}
@override
Future<Unit> updateBookings(int bookingId) async {
  await supabase
      .from('bookings')
      .update({'status': 'completed'})
      .eq('id', bookingId)
      .or('status.eq.pending,status.eq.confirmed');

  return unit;
}

  @override
  Future<List<BookingModel>> searchField(String query) async {
    final code = query.trim();

    final result = await supabase
        .from('bookings')
        .select()
        .ilike('booking_code', '%$code%')
        .order('created_at', ascending: false);
            print(result);


    return result.map((json) => BookingModel.fromJson(json)).toList();
  }
}
