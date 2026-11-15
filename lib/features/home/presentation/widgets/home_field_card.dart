import 'package:adminplayzone/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:simple_animations/animation_builder/play_animation_builder.dart';
import 'package:simple_animations/movie_tween/movie_tween.dart';

class HomeFieldCard extends StatelessWidget {
  const HomeFieldCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // ═══════════════════════════════════════
    // MovieTween
    // ═══════════════════════════════════════
    final animation = MovieTween()

      // ─────────────────────────────────────
      // 1. العنوان
      // يبدأ من اليمين
      // ─────────────────────────────────────
      ..scene(
        begin: Duration.zero,
        duration: const Duration(milliseconds: 800),
      )
          .tween(
            'headerX',
            Tween<double>(
              begin: 30,
              end: 0,
            ),
            curve: Curves.easeOutCubic,
          )
          .tween(
            'headerOpacity',
            Tween<double>(
              begin: 0,
              end: 1,
            ),
            curve: Curves.easeOut,
          )
          

      // ─────────────────────────────────────
      // 2. الإحصائيات
      // تبدأ بعد 150ms
      // وتأتي من الأسفل
      // ─────────────────────────────────────
      ..scene(
        begin: const Duration(milliseconds: 150),
        duration: const Duration(milliseconds: 500),
      )
          .tween(
            'statsY',
            Tween<double>(
              begin: 20,
              end: 0,
            ),
            curve: Curves.easeOutCubic,
          )
          .tween(
            'statsOpacity',
            Tween<double>(
              begin: 0,
              end: 1,
            ),
            curve: Curves.easeOut,
          )

      // ─────────────────────────────────────
      // 3. الحجز القادم
      // يبدأ بعد 300ms
      // ويأتي من اليسار
      // ─────────────────────────────────────
      ..scene(
        begin: const Duration(milliseconds: 800),
        duration: const Duration(milliseconds: 1000),
      )
          .tween(
            'footerX',
            Tween<double>(
              begin: -30,
              end: 0,
            ),
            curve: Curves.easeOutCubic,
          )
          .tween(
            'footerOpacity',
            Tween<double>(
              begin: 0,
              end: 1,
            ),
            curve: Curves.easeOut,
          );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 8.0,
      ),
      child: Card(
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 8.0,
          ),
          child: PlayAnimationBuilder<Movie>(
            tween: animation,
            duration: animation.duration,
            builder: (context, value, child) {
          
              final headerX = value.get('headerX') as double;

              final headerOpacity =
                  (value.get('headerOpacity') as double).clamp(
                0.0,
                1.0,
              );

              final statsY = value.get('statsY') as double;

              final statsOpacity =
                  (value.get('statsOpacity') as double).clamp(
                0.0,
                1.0,
              );

              final footerX = value.get('footerX') as double;

              final footerOpacity =
                  (value.get('footerOpacity') as double).clamp(
                0.0,
                1.0,
              );

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ═══════════════════════════════════════
                  // العنوان
                  // ═══════════════════════════════════════
                  Opacity(
                    opacity: headerOpacity,
                    child: Transform.translate(
                      offset: Offset(headerX, 0),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(
                            Icons.sports_soccer_rounded,
                            color: colors.primary,
                          ),
                        ),
                        title: Text(
                          'الملعب الأول',
                          style: theme.textTheme.headlineSmall,
                        ),
                        subtitle: Text(
                          'عشب صناعي معتمد',
                          style: theme.textTheme.bodyMedium,
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'متاح الآن',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // ═══════════════════════════════════════
                  // الإحصائيات
                  // ═══════════════════════════════════════
                  Opacity(
                    opacity: statsOpacity,
                    child: Transform.translate(
                      offset: Offset(0, statsY),
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: colors.outline.withOpacity(0.12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildCardInfo(
                                theme: theme,
                                colors: colors,
                                icon: Icons.calendar_month_rounded,
                                title: 'حجوزات اليوم',
                                text: '5',
                                isv: true,
                              ),
                            ),
                            Expanded(
                              child: _buildCardInfo(
                                theme: theme,
                                colors: colors,
                                icon: Icons.monetization_on,
                                title: 'الإيرادات',
                                text: '5000 ر.ي',
                                isv: false,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ═══════════════════════════════════════
                  // القسم السفلي
                  // ═══════════════════════════════════════
                  Opacity(
                    opacity: footerOpacity,
                    child: Transform.translate(
                      offset: Offset(footerX, 0),
                      child: ListTile(
                        leading: Icon(
                          Icons.timer_rounded,
                          color: AppColors.lightTertiary,
                        ),
                        title: Text(
                          'الحجز القادم',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          'من 6 صباحًا إلى 3 فجرًا',
                          style: theme.textTheme.bodyMedium,
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: theme.cardColor,
                            border: Border.all(
                              color: theme.dividerColor.withOpacity(0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'عرض الفترات',
                                style: theme.textTheme.labelMedium,
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 14,
                                color: colors.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════
  // معلومات الإحصائيات
  // بدون Animation هنا
  // لأن الـ MovieTween أصبح مسؤولًا عن
  // Animation القسم بالكامل
  // ═══════════════════════════════════════
  Widget _buildCardInfo({
    required ThemeData theme,
    required ColorScheme colors,
    required IconData icon,
    required String title,
    required String text,
    required bool isv,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isv ? AppColors.lightPrimary : AppColors.lightTertiary,
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: isv ? AppColors.lightPrimary : AppColors.lightTertiary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
