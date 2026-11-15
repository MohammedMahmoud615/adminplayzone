
import 'package:adminplayzone/core/theme/app_colors.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:adminplayzone/features/bookings/presentation/pages/my_bookings_page.dart';
import 'package:adminplayzone/features/field/presentation/blocs/bloc/field_bloc.dart';
import 'package:adminplayzone/features/field/presentation/pages/field_screen.dart';
import 'package:adminplayzone/features/home/presentation/pages/home_screen.dart';
import 'package:adminplayzone/features/profile/presentation/pages/profile_page.dart';
import 'package:adminplayzone/features/reports/presentation/blocs/bloc/reports_bloc.dart';
import 'package:adminplayzone/features/reports/presentation/pages/report_screen.dart';
import 'package:adminplayzone/injection_container.dart';

import 'package:custom_navigation_bar/custom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// أنواع الأخطاء الخاصة بالتطبيق
class _NetworkException implements Exception {}

class _UserMessageException implements Exception {
  final String message;

  const _UserMessageException(this.message);
}

class PageNavigationBar extends StatefulWidget {
  const PageNavigationBar({super.key});

  @override
  State<PageNavigationBar> createState() => _NavigationBarState();
}

class _NavigationBarState extends State<PageNavigationBar> {
  int? selectedIndex;

  late Future<String> _roleFuture;

  @override
  void initState() {
    super.initState();
    _roleFuture = _loadUserRole();
  }

  // التحقق من أخطاء الاتصال
  bool _isNetworkError(Object error) {
    if (error is _NetworkException) return true;

    final message = error.toString().toLowerCase();

    return message.contains('socket') ||
        message.contains('host lookup') ||
        message.contains('clientexception') ||
        message.contains('no address associated') ||
        message.contains('network is unreachable') ||
        message.contains('connection refused') ||
        message.contains('connection reset') ||
        message.contains('failed host lookup') ||
        message.contains('timed out') ||
        message.contains('socketexception') ||
        message.contains('failed to connect') ||
        message.contains('network request failed');
  }

  // تحويل الأخطاء إلى رسائل واضحة للمستخدم
  String _getErrorMessage(Object error) {
    if (_isNetworkError(error)) {
      return 'تعذر الاتصال بالخادم.\n'
          'يرجى التأكد من اتصال الإنترنت والمحاولة مرة أخرى.';
    }

    if (error is _UserMessageException) {
      return error.message;
    }

    return 'حدث خطأ غير متوقع أثناء التحقق من حسابك.\n'
        'يرجى المحاولة مرة أخرى.';
  }

  // جلب صلاحيات المستخدم
  Future<String> _loadUserRole() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw const _UserMessageException(
          'انتهت جلسة تسجيل الدخول، يرجى تسجيل الدخول مرة أخرى.',
        );
      }

      final profile = await supabase
          .from('profiles')
          .select('role, is_active')
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null) {
        throw const _UserMessageException(
          'لم يتم العثور على بيانات حسابك.',
        );
      }

      if (profile['is_active'] != true) {
        throw const _UserMessageException(
          'حسابك غير نشط، يرجى التواصل مع الإدارة.',
        );
      }

      final role = profile['role'] as String?;

      if (role != 'owner' && role != 'booking_staff') {
        throw const _UserMessageException(
          'ليس لديك صلاحية الدخول إلى هذا التطبيق.',
        );
      }

      return role!;
    } catch (e) {
      if (e is _NetworkException ||
          e is _UserMessageException) {
        rethrow;
      }

      if (_isNetworkError(e)) {
        throw _NetworkException();
      }

      rethrow;
    }
  }

  // إعادة المحاولة
  void _retryConnection() {
    setState(() {
      _roleFuture = _loadUserRole();
    });
  }

  // تسجيل الخروج
  Future<void> _signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تعذر تسجيل الخروج، يرجى المحاولة مرة أخرى.',
          ),
        ),
      );
    }
  }

  // واجهة عرض الأخطاء
  Widget _buildErrorScreen(Object error) {
    final isNetworkError = _isNetworkError(error);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isNetworkError
                    ? Icons.wifi_off_rounded
                    : Icons.lock_outline_rounded,
                size: 65,
                color: isNetworkError
                    ? Colors.orange
                    : Colors.red,
              ),

              const SizedBox(height: 20),

              Text(
                isNetworkError
                    ? 'تعذر الاتصال'
                    : 'تعذر الدخول',
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                _getErrorMessage(error),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.7,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 28),

              if (isNetworkError)
                ElevatedButton.icon(
                  onPressed: _retryConnection,
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة المحاولة'),
                )
              else
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _retryConnection,
                      icon: const Icon(Icons.refresh),
                      label: const Text('إعادة المحاولة'),
                    ),

                    const SizedBox(height: 10),

                    TextButton.icon(
                      onPressed: _signOut,
                      icon: const Icon(Icons.logout),
                      label: const Text('تسجيل الخروج'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _roleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildErrorScreen(snapshot.error!);
        }

        if (!snapshot.hasData) {
          return _buildErrorScreen(
            const _UserMessageException(
              'تعذر التحقق من بيانات حسابك.',
            ),
          );
        }

        final role = snapshot.data!;
        final isOwner = role == 'owner';

        // صفحات صاحب الملعب والموظف
        final pages = isOwner
            ? <Widget>[
                BlocProvider(
                  create: (_) => sl<ReportsBloc>(),
                  child: const ReportsPage(),
                ),
                BlocProvider<FieldBloc>(
                  create: (_) => sl<FieldBloc>(),
                  child: const FieldScreen(),
                ),
                BlocProvider<BookingBloc>(
                  create: (_) => sl<BookingBloc>(),
                  child: const MyBookingsPage(),
                ),
                const HomeScreen(),
              ]
            : <Widget>[
                const ProfilePage(),
                BlocProvider<BookingBloc>(
                  create: (_) => sl<BookingBloc>(),
                  child: const MyBookingsPage(),
                ),
              ];

        final currentIndex = selectedIndex ??
            (isOwner ? 3 : 0);

        final safeIndex = currentIndex < pages.length
            ? currentIndex
            : 0;

        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        final items = isOwner
            ? <CustomNavigationBarItem>[
                CustomNavigationBarItem(
                  icon: const Icon(Icons.analytics_outlined),
                  selectedIcon: const Icon(Icons.analytics),
                  title: Text(
                    'الإحصائيات',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                CustomNavigationBarItem(
                  icon: const Icon(Icons.stadium_outlined),
                  selectedIcon: const Icon(Icons.stadium),
                  title: Text(
                    'الملاعب',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                CustomNavigationBarItem(
                  icon: const Icon(Icons.calendar_month_outlined),
                  selectedIcon: const Icon(Icons.calendar_month),
                  title: Text(
                    'الحجوزات',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                CustomNavigationBarItem(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  title: Text(
                    'الرئيسية',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              ]
            : <CustomNavigationBarItem>[
                CustomNavigationBarItem(
                  icon: const Icon(Icons.person),
                  selectedIcon: const Icon(Icons.analytics),
                  title: Text(
                    'الملف الشخصي',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                CustomNavigationBarItem(
                  icon: const Icon(Icons.calendar_month_outlined),
                  selectedIcon: const Icon(Icons.calendar_month),
                  title: Text(
                    'الحجوزات',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              ];

        return Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.06, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey<int>(safeIndex),
              child: pages[safeIndex],
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    blurRadius: 20,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CustomNavigationBar(
                  currentIndex: safeIndex,
                  onTap: (index) {
                    if (index == safeIndex) return;
                    setState(() => selectedIndex = index);
                  },
                  backgroundColor: colorScheme.surface,
                  isFloating: false,
                  elevation: 0,
                  borderRadius: const Radius.circular(24),
                  bubbleCurve: Curves.easeOutBack,
                  scaleCurve: Curves.easeOutBack,
                  scaleFactor: 0.25,
                  iconSize: 25,
                  selectedColor: AppColors.primary,
                  unSelectedColor:
                      colorScheme.onSurface.withValues(alpha: 0.48),
                  strokeColor: AppColors.primary,
                  items: items,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
