
import 'package:flutter/material.dart';

import 'package:adminplayzone/features/reports/domain/entities/revenue_statistics_entity.dart';
import 'report_stat_card.dart';

class RevenueStatisticsSection extends StatelessWidget {
  final RevenueStatisticsEntity data;

  const RevenueStatisticsSection({
    super.key,
    required this.data,
  });

  String _money(num value) {
    return '${value.toStringAsFixed(0)} ريال';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final items = [
      _RevenueItem(
        title: 'قيمة الحجوزات',
        value: _money(data.totalBookingValue),
        icon: Icons.receipt_long_outlined,
        color: colors.primary,
      ),
      _RevenueItem(
        title: 'المبالغ المحصلة',
        value: _money(data.collectedAmount),
        icon: Icons.account_balance_wallet_outlined,
        color: colors.tertiary,
      ),
      _RevenueItem(
        title: 'العربون',
        value: _money(data.depositAmount),
        icon: Icons.payments_outlined,
        color: colors.secondary,
      ),
      _RevenueItem(
        title: 'المبالغ المتبقية',
        value: _money(data.remainingAmount),
        icon: Icons.money_off_outlined,
        color: colors.error,
      ),
      _RevenueItem(
        title: 'إجمالي الحجوزات',
        value: '${data.totalBookings}',
        icon: Icons.calendar_month_outlined,
        color: colors.primary,
      ),
      _RevenueItem(
        title: 'المدفوعة بالكامل',
        value: '${data.paidBookings}',
        icon: Icons.check_circle_outline,
        color: colors.tertiary,
      ),
      
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إحصائيات الإيرادات',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'ملخص مالي للحجوزات خلال الفترة المحددة',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 700 ? 4 : 2;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 155,
              ),
              itemBuilder: (context, index) {
                final item = items[index];

                return ReportStatCard(
                  title: item.title,
                  value: item.value,
                  icon: item.icon,
                  accentColor: item.color,
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _RevenueItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _RevenueItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}
