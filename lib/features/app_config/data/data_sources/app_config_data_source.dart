import 'package:adminplayzone/features/app_config/data/models/app_config_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AppConfigDataSource {
  Future<AppConfigModel> getAppConfig();
}

class AppConfigDataSourceImpl implements AppConfigDataSource {
  final SupabaseClient supabase;

  AppConfigDataSourceImpl({
    required this.supabase,
  });

  @override
  Future<AppConfigModel> getAppConfig() async {
    final response = await supabase
        .from('app_config')
        .select(
          'is_enabled, message, minimum_version, latest_version',
        )
        .eq('id', 1)
        .single();

    return AppConfigModel.fromMap(response);
  }
}