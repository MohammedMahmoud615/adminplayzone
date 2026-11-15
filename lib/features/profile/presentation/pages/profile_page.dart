import 'package:adminplayzone/features/profile/presentation/widgets/profile_action_buttons.dart';
import 'package:adminplayzone/features/profile/presentation/widgets/profile_header.dart';
import 'package:adminplayzone/features/profile/presentation/widgets/profile_info_card.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    final email = user?.email ?? 'غير محدد';
    final metadata = user?.userMetadata ?? {};

    final fullName =
        metadata['full_name']?.toString() ?? 'مستخدم كلاسيكو ';

    final phone = metadata['phone']?.toString() ?? 'غير محدد';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'الملف الشخصي',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              ProfileHeader(
                fullName: fullName,
                email: email,
              ),
              const SizedBox(height: 30),
              ProfileInfoCard(
                phone: phone,
                email: email,
              ),
              const SizedBox(height: 30),
              const ProfileActionButtons(),
            ],
          ),
        ),
      ),
    );
  }
}