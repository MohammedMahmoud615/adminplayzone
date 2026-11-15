import 'package:adminplayzone/features/reports/domain/entities/top_customer_entity.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:simple_animations/animation_builder/play_animation_builder.dart';

class TopCustomersSection extends StatelessWidget {
  final List<TopCustomerEntity> customers;

  const TopCustomersSection({super.key, required this.customers});

  String _money(num value) {
    return '${NumberFormat('#,##0').format(value)} ريال';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'أفضل العملاء',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'العملاء الأكثر حجزًا خلال الفترة المحددة',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),

        if (customers.isEmpty)
          _buildEmptyState(context)
        else
          ...List.generate(
            customers.length,
            (index) => _CustomerCard(
              customer: customers[index],
              rank: index + 1,
              moneyFormatter: _money,
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.people_outline,
                size: 48,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'لا يوجد عملاء في هذه الفترة',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'ستظهر هنا بيانات العملاء عند توفر الحجوزات.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final TopCustomerEntity customer;
  final int rank;
  final String Function(num) moneyFormatter;

  const _CustomerCard({
    required this.customer,
    required this.rank,
    required this.moneyFormatter,
  });

  Color _rankColor(ColorScheme colors) {
    switch (rank) {
      case 1:
        return const Color(0xFFD4A017);
      case 2:
        return const Color(0xFF8A98A8);
      case 3:
        return const Color(0xFFB87333);
      default:
        return colors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final rankColor = _rankColor(colors);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCustomerHeader(theme, colors, rankColor),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إجمالي قيمة الحجوزات',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
            
PlayAnimationBuilder<double>(
  tween: Tween<double>(
    begin: 0,
    end: customer.totalBookingValue.toDouble(),
  ),
  duration: const Duration(seconds: 2),
  curve: Curves.easeOutCubic,
  builder: (context, value, child) {
    return Text(
      moneyFormatter(value.round()),
      style: theme.textTheme.titleLarge?.copyWith(
        color: colors.primary,
        fontWeight: FontWeight.bold,
      ),
    );
  },
),

                ],
              ),
            ),
            const SizedBox(height: 16),
            _InfoRow(
              icon: Icons.account_balance_wallet_outlined,
              title: 'المبلغ المدفوع',
              value: moneyFormatter(customer.totalPaid),
            ),
            if (customer.lastBookingDate != null) ...[
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                title: 'آخر حجز',
                value: DateFormat(
                  'yyyy/MM/dd',
                ).format(customer.lastBookingDate!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerHeader(
    ThemeData theme,
    ColorScheme colors,
    Color rankColor,
  ) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: rankColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: rank <= 3
                ? Icon(Icons.emoji_events_outlined, color: rankColor, size: 26)
                : Text(
                    '$rank',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: rankColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                customer.customerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 5),
              

PlayAnimationBuilder<int>(
  tween: IntTween(
    begin: 0,
    end: customer.totalBookings.toInt(),
  ),
  duration: const Duration(seconds: 2),
  builder: (context, animatedValue, child) {
    return Text(
      '$animatedValue حجز',
      style: theme.textTheme.bodySmall?.copyWith(
        color: colors.onSurfaceVariant,
      ),
    );
  },
),


                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: rankColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '#$rank',
            style: theme.textTheme.labelLarge?.copyWith(
              color: rankColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // التحقق هل القيمة مبلغ مالي أم نص عادي.
    final hasCurrency = value.contains('ريال');

    // إزالة العملة والفواصل قبل تحويل القيمة إلى رقم.
    final normalizedValue = value
        .replaceAll('ريال', '')
        .replaceAll(',', '')
        .trim();

    final numericValue = num.tryParse(normalizedValue);

    return Row(
      children: [
        Icon(icon, size: 19, color: colors.onSurfaceVariant),
        const SizedBox(width: 10),

        Expanded(
          child: Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),

        const SizedBox(width: 8),

        Flexible(
          child: numericValue == null
              // إذا كانت القيمة تاريخًا أو نصًا، نعرضها كما هي.
              ? Text(
                  value,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                )
              // إذا كانت رقمًا، نعرضه بحركة تدريجية.
              : PlayAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: numericValue.round()),
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, child) {
                    final formattedValue = NumberFormat(
                      '#,##0',
                    ).format(animatedValue);

                    return Text(
                      hasCurrency ? '$formattedValue ريال' : formattedValue,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
