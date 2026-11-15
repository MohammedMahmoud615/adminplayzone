import 'package:adminplayzone/features/blocked_periods/presentation/pages/blocked_periods_page.dart';
import 'package:adminplayzone/features/employees/presentation/blocs/bloc/employees_bloc.dart';
import 'package:adminplayzone/features/employees/presentation/pages/employees_page.dart';
import 'package:adminplayzone/features/home/presentation/widgets/home_list_card_info.dart';
import 'package:adminplayzone/features/home/presentation/widgets/home_quick_actions.dart';
import 'package:adminplayzone/features/notifications/presentation/blocs/bloc/notification_bloc.dart';
import 'package:adminplayzone/features/notifications/presentation/pages/send_notification_page.dart';
import 'package:adminplayzone/features/profile/presentation/pages/profile_page.dart';
import 'package:adminplayzone/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'الرئيسية',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                width: 150,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    DialogRoute(
                      context: context,
                      builder: (context) => ProfilePage(),
                    ),
                  ),
                  icon: Icon(Icons.person),
                  label: Text("ملف الشخصي"),
                ),
              ),
            ),
          ],
        ),
        body: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: HomListCardInfo()),
            SliverToBoxAdapter(
              child: HomeQuickActions(
                onBlockedPeriodsTap: () => Navigator.push(
                  context,
                  DialogRoute(
                    context: context,
                    builder: (context) => BlockedPeriodsPage(),
                  ),
                ),
                onEmployeesTap: () => Navigator.push(
                  context,
                  DialogRoute(
                    context: context,
                    builder: (context) => BlocProvider(
                      create: (_) => sl<EmployeesBloc>(),
                      child: const EmployeesPage(),
                    ),
                  ),
                ),
                onNotificationsTap: () => Navigator.push(
                  context,
                  DialogRoute(
                    context: context,
                    builder: (context) => BlocProvider(
                      create: (_) => sl<NotificationBloc>(),
                      child: const SendNotificationPage(),
                    ),
                  ),
                ),
                onDeletionRequestsTap: () {},
              ),
            ),
            // const HomeListBookings(),
          ],
        ),
      ),
    );
  }
}
