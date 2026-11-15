import 'package:flutter/material.dart';
import 'package:simple_animations/simple_animations.dart';

class ReportStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? accentColor;
  final String? subtitle;

  const ReportStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.accentColor,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = accentColor ?? colors.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: colors.background,

        border: Border.all(color:  accent.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),

              boxShadow: [
                BoxShadow(
                  blurRadius: 50,
                  color: accentColor!.withValues(alpha: 0.8),
                  spreadRadius: 0.1,
                  blurStyle: BlurStyle.outer,
                ),
              ],
              border: Border.all(color: accent.withValues(alpha: 0.30)),

            ),
            child: Icon(icon, color: accent, size: 23),
          ),
          const SizedBox(height: 18),
          PlayAnimationBuilder<int>(
            tween: IntTween(
              begin: 0,
              end: int.parse(value.replaceAll('ريال', '').trim()),
            ),
            duration: const Duration(seconds: 2),
            builder: (context, animatedValue, child) {
              final hasCurrency = value.contains('ريال');

              return Text(
                hasCurrency ? '$animatedValue ريال' : '$animatedValue',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 5),
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
