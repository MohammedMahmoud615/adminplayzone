import 'package:adminplayzone/core/theme/app_theme.dart';
import 'package:adminplayzone/features/app_config/domain/entities/app_config_entity.dart';
import 'package:adminplayzone/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:adminplayzone/features/app_config/presentation/pages/maintenance_app.dart';
import 'package:adminplayzone/features/app_config/presentation/pages/update_app_page.dart';
import 'package:adminplayzone/features/auth/presentation/pages/login_screen.dart';
import 'package:adminplayzone/injection_container.dart';
import 'package:adminplayzone/page_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تفعيل اللغة العربية للتواريخ
  await initializeDateFormatting('ar', null);

    // تهيئة Supabase
await Supabase.initialize(
    url: 'https://wvchncfsyhngctqdxjcn.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Ind2Y2huY2ZzeWhuZ2N0cWR4amNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTA0MDY1MjQsImV4cCI6MjEwNTk4MjUyNH0.QAOytCpIS85kWLfJFT5kAqIfKfXYDGwIH7mpPuYyxYc',
  );

  // تهيئة GetIt
  await init();

  // فحص إعدادات التطبيق
  final appConfigRepository = sl<AppConfigRepository>();

  final result = await appConfigRepository.getAppConfig();

  final app = result.fold<Widget>(
    // في حالة حدوث خطأ أثناء الفحص
    (failure) {
      debugPrint('App Config Error: ${failure.message}');

      // في حالة فشل الاتصال نسمح بفتح التطبيق
      return const MyApp();
    },

    // في حالة نجاح الفحص
    (AppConfigEntity config) {
      // ==========================================
      // 1. فحص الصيانة
      // ==========================================

      if (!config.isEnabled) {
        return MaintenanceApp(
          message: config.message,
        );
      }

      // ==========================================
      // 2. فحص الإصدار
      // ==========================================

      const currentVersion = '1.0.0';

      if (isVersionLower(
        currentVersion,
        config.minimumVersion,
      )) {
        return UpdateAppPage(
          message: 'يتوفر إصدار جديد من التطبيق. يرجى تحديث التطبيق للمتابعة.',
        );
      }

      // ==========================================
      // 3. التطبيق يعمل والإصدار مسموح
      // ==========================================

      return const MyApp();
    },
  );

  runApp(app);
}

/// مقارنة إصدارات التطبيق
///
/// مثال:
/// currentVersion = 1.0.0
/// minimumVersion = 1.0.1
///
/// النتيجة = true
///
/// أي أن الإصدار الحالي أقدم من الحد الأدنى.
bool isVersionLower(
  String currentVersion,
  String minimumVersion,
) {
  final current = currentVersion
      .split('.')
      .map((e) => int.tryParse(e) ?? 0)
      .toList();

  final minimum = minimumVersion
      .split('.')
      .map((e) => int.tryParse(e) ?? 0)
      .toList();

  while (current.length < 3) {
    current.add(0);
  }

  while (minimum.length < 3) {
    minimum.add(0);
  }

  for (int i = 0; i < 3; i++) {
    if (current[i] < minimum[i]) {
      return true;
    }

    if (current[i] > minimum[i]) {
      return false;
    }
  }

  return false;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // معرفة هل المستخدم مسجل دخول أم لا
    final session = Supabase.instance.client.auth.currentSession;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Football Booking',

      // الثيم النهاري
      theme: AppTheme.lightTheme,

      // الثيم الليلي
      darkTheme: AppTheme.darkTheme,

      // استخدام إعداد الجهاز
      themeMode: ThemeMode.system,

      // تحديد الصفحة الأولى
      home: session != null
          ? const PageNavigationBar()
          : const LoginScreen(),
    );
  }
}