import 'package:adminplayzone/features/app_config/domain/entities/app_config_entity.dart';

class AppConfigModel extends AppConfigEntity {
  const AppConfigModel({
    required super.isEnabled,
    required super.message,
    required super.minimumVersion,
    required super.latestVersion,
  });

  factory AppConfigModel.fromMap(Map<String, dynamic> map) {
    return AppConfigModel(
      isEnabled: map['is_enabled'] as bool? ?? true,
      message: map['message']?.toString() ?? 'التطبيق متوقف مؤقتًا',
      minimumVersion: map['minimum_version']?.toString() ?? '1.0.0',
      latestVersion: map['latest_version']?.toString() ?? '1.0.0',
    );
  }
}