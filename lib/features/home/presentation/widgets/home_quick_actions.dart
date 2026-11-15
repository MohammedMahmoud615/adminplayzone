import 'package:flutter/material.dart';

class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({
    super.key,
    required this.onBlockedPeriodsTap,
    required this.onEmployeesTap,
    required this.onNotificationsTap,
    required this.onDeletionRequestsTap,
  });

  final VoidCallback onBlockedPeriodsTap;
  final VoidCallback onEmployeesTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onDeletionRequestsTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الإدارة السريعة',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 14),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _QuickActionCard(
                title: 'الفترات المحجوزة',
                subtitle: 'تجميد أوقات محددة',
                icon: Icons.calendar_month_rounded,
                color: const Color(0xFF00C853),
                onTap: onBlockedPeriodsTap,
              ),
              _QuickActionCard(
                title: 'الموظفون',
                subtitle: 'إدارة وإضافة موظفين',
                icon: Icons.groups_rounded,
                color: const Color(0xFF29B6F6),
                onTap: onEmployeesTap,
              ),
              _QuickActionCard(
                title: 'الإشعارات',
                subtitle: 'إرسال إشعارات للعملاء',
                icon: Icons.notifications_active_rounded,
                color: const Color(0xFFFFB300),
                onTap: onNotificationsTap,
              ),
            
              _QuickActionCard(
                title: 'طلبات حذف الحسابات',
                subtitle: 'مراجعة واستعادة الحسابات',
                icon: Icons.person_remove_alt_1_rounded,
                color: const Color(0xFFEF5350),
                onTap: onDeletionRequestsTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withValues(alpha: 0.30),
            ),
          ),
        child: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      border: Border.all(color:color.withValues(alpha: 0.8),
),
boxShadow: [BoxShadow(blurRadius: 50,color: color.withValues(alpha: 0.8),spreadRadius: 0.1,blurStyle: BlurStyle.outer),]
      ),
      
      child: Icon(
        icon,
        color: Theme.of(context).colorScheme.onBackground,
        size: 23,
      ),
    ),
    const SizedBox(height: 8),

    Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),

    const SizedBox(height: 4),

    Expanded(
      child: Text(
        subtitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontSize: 11,
        ),
      ),
    ),
  ],
),        ),
      ),
    );
  }
}
