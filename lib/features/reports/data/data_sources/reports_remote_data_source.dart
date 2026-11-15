import 'package:adminplayzone/features/reports/data/models/top_customer_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/booking_report_model.dart';
import '../models/field_statistics_model.dart';
import '../models/revenue_chart_model.dart';
import '../models/revenue_statistics_model.dart';
import '../models/statistics_overview_model.dart';

abstract class ReportsRemoteDataSource {
  Future<StatisticsOverviewModel> getStatisticsOverview({
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<RevenueStatisticsModel> getRevenueStatistics({
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<List<RevenueChartModel>> getRevenueChart({
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<List<FieldStatisticsModel>> getFieldStatistics({
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<List<BookingReportModel>> getBookingsReport({
    required DateTime startDate,
    required DateTime endDate,
    String? status,
  });

  Future<List<TopCustomerModel>> getTopCustomers({
    required DateTime startDate,
    required DateTime endDate,
  });
}

class ReportsRemoteDataSourceImpl implements ReportsRemoteDataSource {
  final SupabaseClient supabaseClient;

  ReportsRemoteDataSourceImpl(this.supabaseClient);

  // ============================================================
  // الإحصائيات العامة
  // ============================================================

  @override
  Future<StatisticsOverviewModel> getStatisticsOverview({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final bookings = await _getBookings(startDate: startDate, endDate: endDate);

    final confirmed = _byStatus(bookings, 'confirmed');
    final pending = _byStatus(bookings, 'pending');
    final cancelled = _byStatus(bookings, 'cancelled');
    final revenueBookings = _revenueBookings(bookings);

    final totalBookingValue = _sum(
      bookings.where((row) => !_isStatus(row, 'cancelled')),
      (row) => _number(row['price']),
    );

    final collectedAmount = _sum(
      revenueBookings,
      (row) => _number(row['deposit_amount']),
    );

    final remainingAmount = _sum(revenueBookings, _remaining);

    final customers = bookings
        .where((row) => !_isStatus(row, 'cancelled'))
        .map((row) => row['user_id'])
        .where((id) => id != null)
        .toSet();

    return StatisticsOverviewModel(
      totalBookings: bookings.length,
      confirmedBookings: confirmed.length,
      pendingBookings: pending.length,
      cancelledBookings: cancelled.length,
      totalCustomers: customers.length,
      totalBookingValue: totalBookingValue,
      collectedAmount: collectedAmount,
      remainingAmount: remainingAmount,
    );
  }

  // ============================================================
  // إحصائيات الإيرادات
  // تشمل الحجوزات المؤكدة والمكتملة
  // ============================================================

  @override
  Future<RevenueStatisticsModel> getRevenueStatistics({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final bookings = await _getBookings(startDate: startDate, endDate: endDate);

    final revenueBookings = _revenueBookings(bookings);

    final totalBookingValue = _sum(
      revenueBookings,
      (row) => _number(row['price']),
    );

    final depositAmount = _sum(
      revenueBookings,
      (row) => _number(row['deposit_amount']),
    );

    return RevenueStatisticsModel(
      totalBookingValue: totalBookingValue,
      collectedAmount: depositAmount,
      depositAmount: depositAmount,
      remainingAmount: _sum(revenueBookings, _remaining),
      totalBookings: revenueBookings.length,
      paidBookings: revenueBookings.where((row) {
        final price = _number(row['price']);
        final deposit = _number(row['deposit_amount']);

        return price > 0 && deposit >= price;
      }).length,
      unpaidBookings: revenueBookings.where((row) {
        return _number(row['deposit_amount']) <= 0;
      }).length,
    );
  }

  // ============================================================
  // الرسم البياني للإيرادات
  // ============================================================

  @override
  Future<List<RevenueChartModel>> getRevenueChart({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final bookings = await _getBookings(startDate: startDate, endDate: endDate);

    final totals = <String, double>{};
    final counts = <String, int>{};

    for (final row in _revenueBookings(bookings)) {
      final rawDate = row['booking_date'];
      if (rawDate == null) continue;

      final date = DateTime.tryParse(rawDate.toString());
      if (date == null) continue;

      final key = _dateOnly(date);

      totals[key] = (totals[key] ?? 0) + _number(row['deposit_amount']);

      counts[key] = (counts[key] ?? 0) + 1;
    }

    final days = totals.keys.toList()..sort();

    return days.map((day) {
      return RevenueChartModel(
        date: DateTime.parse(day),
        amount: totals[day] ?? 0,
        bookingsCount: counts[day] ?? 0,
      );
    }).toList();
  }

  // ============================================================
  // إحصائيات الملاعب ونسبة الإشغال
  // ============================================================

  @override
  Future<List<FieldStatisticsModel>> getFieldStatistics({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (endDate.isBefore(startDate)) {
      return [];
    }

    final bookings = await _getBookings(startDate: startDate, endDate: endDate);

    final response = await supabaseClient
        .from('fields')
        .select('id, name, opening_time, closing_time, working_days');

    final fields = List<Map<String, dynamic>>.from(response);

    final occupiedBookings = bookings.where((row) {
      return _isStatus(row, 'completed');
    }).toList();

    final results = <FieldStatisticsModel>[];

    for (final field in fields) {
      final rawFieldId = field['id'];
      if (rawFieldId == null) continue;

      final fieldId = rawFieldId.toString();

      final fieldBookings = occupiedBookings.where((row) {
        return row['field_id']?.toString() == fieldId;
      }).toList();

      final openingMinutes = _timeToMinutes(field['opening_time']);
      final closingMinutes = _timeToMinutes(field['closing_time']);

      final workingDays = _parseWorkingDays(field['working_days']);

      double availableMinutes = 0;
      double bookedMinutes = 0;

      var currentDate = DateTime(
        startDate.year,
        startDate.month,
        startDate.day,
      );

      final lastDate = DateTime(endDate.year, endDate.month, endDate.day);

      while (!currentDate.isAfter(lastDate)) {
        final projectDay = _projectWeekday(currentDate);

        if (workingDays.contains(projectDay) &&
            closingMinutes > openingMinutes) {
          availableMinutes += closingMinutes - openingMinutes;

          final dateKey = _dateOnly(currentDate);

          for (final booking in fieldBookings) {
            final bookingDate = booking['booking_date']?.toString();

            if (bookingDate == null ||
                bookingDate.length < 10 ||
                bookingDate.substring(0, 10) != dateKey) {
              continue;
            }

            final bookingStart = _timeToMinutes(booking['start_time']);
            final bookingEnd = _timeToMinutes(booking['end_time']);

            if (bookingEnd <= bookingStart) continue;

            final effectiveStart = bookingStart < openingMinutes
                ? openingMinutes
                : bookingStart;

            final effectiveEnd = bookingEnd > closingMinutes
                ? closingMinutes
                : bookingEnd;

            if (effectiveEnd > effectiveStart) {
              bookedMinutes += effectiveEnd - effectiveStart;
            }
          }
        }

        currentDate = currentDate.add(const Duration(days: 1));
      }

      double occupancyPercentage = 0;

      if (availableMinutes > 0) {
        occupancyPercentage = (bookedMinutes / availableMinutes) * 100;

        occupancyPercentage = occupancyPercentage.clamp(0.0, 100.0).toDouble();
      }

      results.add(
        FieldStatisticsModel(
          fieldId: fieldId,
          fieldName: field['name']?.toString() ?? 'بدون اسم',
          totalBookings: fieldBookings.length,
          totalBookingValue: _sum(
            fieldBookings,
            (row) => _number(row['price']),
          ),
          collectedAmount: _sum(
            fieldBookings,
            (row) => _number(row['deposit_amount']),
          ),
          occupancyPercentage: occupancyPercentage,
        ),
      );
    }

    return results;
  }

  // ============================================================
  // تقرير الحجوزات
  // ============================================================

  @override
  Future<List<BookingReportModel>> getBookingsReport({
    required DateTime startDate,
    required DateTime endDate,
    String? status,
  }) async {
    var query = supabaseClient
        .from('bookings')
        .select('''
          id,
          booking_code,
          user_id,
          field_id,
          booking_date,
          start_time,
          end_time,
          price,
          deposit_amount,
          status,
          fields(name)
        ''')
        .gte('booking_date', _dateOnly(startDate))
        .lte('booking_date', _dateOnly(endDate));

    if (status != null && status.isNotEmpty) {
      query = query.eq('status', status);
    }

    final response = await query.order('booking_date', ascending: false);

    final bookings = List<Map<String, dynamic>>.from(response);

    final userIds = bookings
        .map((row) => row['user_id']?.toString())
        .whereType<String>()
        .toSet();

    final customerNames = await _getCustomerNames(userIds);

    final result = <BookingReportModel>[];

    for (final row in bookings) {
      final price = _number(row['price']);
      final deposit = _number(row['deposit_amount']);

      final relation = row['fields'];

      final fieldName = relation is Map
          ? relation['name']?.toString() ?? 'ملعب'
          : 'ملعب';

      final userId = row['user_id']?.toString();

      result.add(
        BookingReportModel(
          bookingId: row['id'].toString(),
          bookingCode: row['booking_code']?.toString() ?? '',
          customerName: userId == null
              ? 'عميل محذوف'
              : customerNames[userId] ?? 'اسم غير متوفر',
          fieldName: fieldName,
          bookingDate: DateTime.parse(row['booking_date'].toString()),
          startTime: row['start_time']?.toString() ?? '',
          endTime: row['end_time']?.toString() ?? '',
          bookingPrice: price,
          depositAmount: deposit,
          remainingAmount: _remaining(row),
          status: row['status']?.toString() ?? '',
        ),
      );
    }

    return result;
  }

  // ============================================================
  // أفضل العملاء
  // ============================================================

  @override
  Future<List<TopCustomerModel>> getTopCustomers({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final bookings = await _getBookings(startDate: startDate, endDate: endDate);

    final validBookings = bookings.where((row) {
      return !_isStatus(row, 'cancelled');
    }).toList();

    final grouped = <String, List<Map<String, dynamic>>>{};

    for (final row in validBookings) {
      final userId = row['user_id']?.toString();

      if (userId == null || userId.isEmpty) continue;

      grouped.putIfAbsent(userId, () => []).add(row);
    }

    final names = await _getCustomerNames(grouped.keys.toSet());

    final customers = <TopCustomerModel>[];

    for (final entry in grouped.entries) {
      final rows = entry.value;
      DateTime? lastBookingDate;

      for (final row in rows) {
        final rawDate = row['booking_date'];
        if (rawDate == null) continue;

        final date = DateTime.tryParse(rawDate.toString());

        if (date != null &&
            (lastBookingDate == null || date.isAfter(lastBookingDate))) {
          lastBookingDate = date;
        }
      }

      customers.add(
        TopCustomerModel(
          userId: entry.key,
          customerName: names[entry.key] ?? 'عميل',
          totalBookings: rows.length,
          totalBookingValue: _sum(rows, (row) => _number(row['price'])),
          totalPaid: _sum(rows, (row) => _number(row['deposit_amount'])),
          lastBookingDate: lastBookingDate,
        ),
      );
    }

    customers.sort((a, b) => b.totalBookings.compareTo(a.totalBookings));

    return customers;
  }

  // ============================================================
  // جلب الحجوزات
  // ============================================================

  Future<List<Map<String, dynamic>>> _getBookings({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final response = await supabaseClient
        .from('bookings')
        .select(
          'id, field_id, user_id, booking_date, '
          'start_time, end_time, price, deposit_amount, status',
        )
        .gte('booking_date', _dateOnly(startDate))
        .lte('booking_date', _dateOnly(endDate));

    return List<Map<String, dynamic>>.from(response);
  }

  // ============================================================
  // جلب أسماء العملاء
  // ============================================================

  Future<Map<String, String>> _getCustomerNames(Set<String> userIds) async {
    if (userIds.isEmpty) return {};

    final response = await supabaseClient
        .from('profiles')
        .select('id, full_name')
        .inFilter('id', userIds.toList());

    final result = <String, String>{};

    for (final profile in List<Map<String, dynamic>>.from(response)) {
      final id = profile['id']?.toString();
      final name = profile['full_name']?.toString();

      if (id != null && name != null && name.isNotEmpty) {
        result[id] = name;
      }
    }

    return result;
  }

  // ============================================================
  // توحيد حالة الحجز
  // ============================================================

  bool _isStatus(Map<String, dynamic> row, String status) {
    return row['status']?.toString().trim().toLowerCase() ==
        status.toLowerCase();
  }

  List<Map<String, dynamic>> _byStatus(
    List<Map<String, dynamic>> rows,
    String status,
  ) {
    return rows.where((row) => _isStatus(row, status)).toList();
  }

  // ============================================================
  // الحجوزات الداخلة في حساب الإيرادات
  // ============================================================

  List<Map<String, dynamic>> _revenueBookings(
    List<Map<String, dynamic>> bookings,
  ) {
    return bookings.where((row) {
      return _isStatus(row, 'confirmed') || _isStatus(row, 'completed');
    }).toList();
  }

  // ============================================================
  // جمع القيم الرقمية
  // ============================================================

  double _sum(
    Iterable<Map<String, dynamic>> rows,
    double Function(Map<String, dynamic>) getValue,
  ) {
    return rows.fold<double>(0, (total, row) => total + getValue(row));
  }

  double _number(dynamic value) {
    if (value is num) return value.toDouble();

    if (value == null) return 0;

    // يدعم الأرقام النصية التي تحتوي مسافات.
    return double.tryParse(value.toString().trim()) ?? 0;
  }

  // ============================================================
  // حساب المبلغ المتبقي
  // ============================================================

  double _remaining(Map<String, dynamic> row) {
    final remaining = _number(row['price']) - _number(row['deposit_amount']);

    return remaining < 0 ? 0 : remaining;
  }

  // ============================================================
  // تحويل الوقت إلى دقائق
  // ============================================================

  int _timeToMinutes(dynamic value) {
    if (value == null) return 0;

    final parts = value.toString().split(':');

    if (parts.length < 2) return 0;

    final hours = int.tryParse(parts[0]) ?? 0;
    final minutes = int.tryParse(parts[1]) ?? 0;

    return hours * 60 + minutes;
  }

  // ============================================================
  // قراءة أيام العمل من Supabase
  // ============================================================

  Set<int> _parseWorkingDays(dynamic value) {
    if (value == null) return {};

    if (value is List) {
      return value
          .map((day) => int.tryParse(day.toString()))
          .whereType<int>()
          .where((day) => day >= 1 && day <= 7)
          .toSet();
    }

    final text = value.toString().trim();

    final cleaned = text
        .replaceAll('{', '')
        .replaceAll('}', '')
        .replaceAll('[', '')
        .replaceAll(']', '');

    return cleaned
        .split(',')
        .map((day) => int.tryParse(day.trim()))
        .whereType<int>()
        .where((day) => day >= 1 && day <= 7)
        .toSet();
  }

  // ============================================================
  // السبت = 1، الأحد = 2، ... الجمعة = 7
  // ============================================================

  int _projectWeekday(DateTime date) {
    return (date.weekday + 1) % 7 + 1;
  }

  // ============================================================
  // تنسيق التاريخ YYYY-MM-DD
  // ============================================================

  String _dateOnly(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}
