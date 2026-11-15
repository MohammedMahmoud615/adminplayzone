
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_event.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/booking_button_seclction.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/booking_list_section.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/booking_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  String? type;

  final TextEditingController searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    type = 'pending';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<BookingBloc>().add(
        GetBookingsEvent(selected: type!),
      );
    });
  }

  // تغيير نوع الحجوزات
  void _onTypeChanged(String value) {
    setState(() {
      type = value;
    });

    // حذف نص البحث
    searchController.clear();

    // تحميل الحجوزات حسب النوع المحدد
    context.read<BookingBloc>().add(
      GetBookingsEvent(selected: value),
    );
  }

  // البحث عن الحجوزات
  void _onSearchChanged(String value) {
    final query = value.trim();

    if (query.isEmpty) {
      context.read<BookingBloc>().add(
        GetBookingsEvent(selected: type!),
      );
    } else {
      context.read<BookingBloc>().add(
        SearchBookingEvent(query),
      );
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'الحجوزات',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          elevation: 0,
        ),
        body: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              BookingSearchField(
                controller: searchController,
                onChanged: _onSearchChanged,
              ),

              BookingButtonSeclction(
                typs: _onTypeChanged,
              ),

              Expanded(
                child: BookingListSection(
                  selectedDate: type ?? 'pending',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
