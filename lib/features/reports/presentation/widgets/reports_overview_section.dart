
import 'package:flutter/material.dart';
import 'package:adminplayzone/features/reports/domain/entities/statistics_overview_entity.dart';
import 'report_stat_card.dart';

class ReportsOverviewSection extends StatelessWidget {
  final StatisticsOverviewEntity data;

  const ReportsOverviewSection({
    super.key,
    required this.data,
  });

  String _money(num value) =>
      '${value.toStringAsFixed(0)} ريال';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final items = [
      _Item('كل الحجوزات', '${data.totalBookings}',
          Icons.calendar_month, colors.primary),
      _Item('المؤكدة', '${data.confirmedBookings}',
          Icons.check_circle_outline, colors.tertiary),
      _Item('المعلقة', '${data.pendingBookings}',
          Icons.pending_outlined, colors.secondary),
      _Item('العملاء', '${data.totalCustomers}',
          Icons.people_outline, colors.primary),
      // _Item('قيمة الحجوزات', _money(data.totalBookingValue),
      //     Icons.receipt_long, colors.primary),
      _Item('المبلغ المحصل', _money(data.collectedAmount),
          Icons.account_balance_wallet_outlined, colors.tertiary),
      _Item('المبلغ المتبقي', _money(data.remainingAmount),
          Icons.money_off_outlined, colors.error),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'نظرة عامة',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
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

class _Item {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _Item(this.title, this.value, this.icon, this.color);
}
