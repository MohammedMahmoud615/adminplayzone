import 'package:adminplayzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:flutter/material.dart';

class TimeSlot {
  final String startTime; // "HH:mm" 24h format
  final String endTime; // "HH:mm" 24h format
  final String displayTime; // Arabic formatted display string
  final bool isBooked;
  final bool isPast;

  bool get isAvailable => !isBooked && !isPast;

  const TimeSlot({
    required this.startTime,
    required this.endTime,
    required this.displayTime,
    this.isBooked = false,
    this.isPast = false,
  });

  TimeSlot copyWith({
    String? startTime,
    String? endTime,
    String? displayTime,
    bool? isBooked,
    bool? isPast,
  }) {
    return TimeSlot(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      displayTime: displayTime ?? this.displayTime,
      isBooked: isBooked ?? this.isBooked,
      isPast: isPast ?? this.isPast,
    );
  }
}

class SlotGenerator {
  static int timeToMinutes(String timeStr) {
    if (timeStr.isEmpty) return 0;

    final parts = timeStr.trim().split(':');

    if (parts.length < 2) return 0;

    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;

    return (hour * 60) + minute;
  }

  
  static String minutesToTime24(int totalMinutes) {
    final hour24 = (totalMinutes ~/ 60) % 24;
    final minute = totalMinutes % 60;

    return '${hour24.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }


  static String minutesToTime12(int totalMinutes) {
    final hour24 = (totalMinutes ~/ 60) % 24;
    final minute = totalMinutes % 60;

    int hour12 = hour24 % 12;

    if (hour12 == 0) {
      hour12 = 12;
    }

    return '${hour12.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

  /// Returns the Arabic period based on the starting time.
  static String getArabicPeriod(int totalMinutes) {
    final hour24 = (totalMinutes ~/ 60) % 24;

    if (hour24 == 0) {
      return 'منتصف الليل';
    }

    if (hour24 < 6) {
      return 'فجرًا';
    }

    if (hour24 < 12) {
      return 'صباحًا';
    }

    if (hour24 < 17) {
      return 'ظهرًا';
    }

    if (hour24 < 20) {
      return 'عصرًا';
    }

    return 'مساءً';
  }


  static String formatSlotTime({
    required int startMinutes,
    required int endMinutes,
  }) {
    final startTime = minutesToTime12(startMinutes);
    final endTime = minutesToTime12(endMinutes);
    final period = getArabicPeriod(startMinutes);

    return '$startTime - $endTime : $period';
  }

  
  static List<TimeSlot> generateSlots({
    required String openingTime,
    required String closingTime,
    required DateTime selectedDate,
    required List<BookingEntity> bookings,
  }) {
    int openMin = timeToMinutes(openingTime);
    int closeMin = timeToMinutes(closingTime);

    // إذا كان وقت الإغلاق أقل من وقت الفتح،
    // فهذا يعني أن الملعب يعمل إلى اليوم التالي.
    if (closeMin <= openMin) {
      closeMin += 24 * 60;
    }

    final now = DateTime.now();

    final bool isToday = DateUtils.isSameDay(
      selectedDate,
      now,
    );

    final int currentMin = (now.hour * 60) + now.minute;

    final List<TimeSlot> slots = [];

    int current = openMin;

    while (current + 60 <= closeMin) {
      final startMin = current;
      final endMin = current + 60;

      // =========================================================
      // حذف الأوقات المنتهية
      // =========================================================
    
      if (isToday && startMin <= currentMin) {
        current += 60;
        continue;
      }

      // =========================================================
      // أوقات الاستخدام الداخلي
      // =========================================================

      final start24 = minutesToTime24(startMin);
      final end24 = minutesToTime24(endMin);

      // =========================================================
      // الوقت الذي يظهر للمستخدم
      // =========================================================

      final displayStr = formatSlotTime(
        startMinutes: startMin,
        endMinutes: endMin,
      );

      // =========================================================
      // التحقق من الحجز
      // =========================================================

      final isBooked = bookings.any((booking) {
        final bookingStart = timeToMinutes(
          booking.startTime,
        );

        return bookingStart == startMin &&
            booking.status.toLowerCase() != 'cancelled';
      });

      // بما أننا حذفنا الأوقات المنتهية من القائمة،
      // فإن أي Slot يصل هنا ليس منتهيًا.
      const isPast = false;

      slots.add(
        TimeSlot(
          startTime: start24,
          endTime: end24,
          displayTime: displayStr,
          isBooked: isBooked,
          isPast: isPast,
        ),
      );

      current += 60;
    }

    return slots;
  }
}