import 'package:adminplayzone/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:simple_animations/simple_animations.dart';

class HomeCardBookings extends StatefulWidget {
  const HomeCardBookings({
    super.key,
    required this.nameField,
    required this.namePlayer,
    required this.startTime,
    required this.endTime,
    required this.prise,
  });

  final String nameField;
  final String namePlayer;
  final String startTime;
  final String endTime;
  final num prise;

  @override
  State<HomeCardBookings> createState() => _HomeCardBookingsState();
}

class _HomeCardBookingsState extends State<HomeCardBookings> {
  bool _isPressed = false;
String _formatTime(String time) {
  final parts = time.split(':');
  final hour = int.parse(parts[0]);
  final minute = int.parse(parts[1]);

  final dateTime = DateTime(2026, 1, 1, hour, minute);

  return DateFormat('hh:mm a', 'ar').format(dateTime);
}


  String _formatPrice(num price) {
    return NumberFormat('#,##0.##', 'en').format(price);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final animation = MovieTween()
      ..scene(
        begin: Duration.zero,
        duration: const Duration(milliseconds: 500),
      )
          .tween(
            'scale',
            Tween<double>(begin: 0.88, end: 1.0),
            curve: Curves.easeOutBack,
          )
          .tween(
            'opacity',
            Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
          )
      ..scene(
        begin: const Duration(milliseconds: 500),
        duration: const Duration(milliseconds: 450),
      )
          .tween(
            'headerX',
            Tween<double>(begin: -25, end: 0),
            curve: Curves.easeOutCubic,
          )
          .tween(
            'headerOpacity',
            Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
          )
      ..scene(
        begin: const Duration(milliseconds: 300),
        duration: const Duration(milliseconds: 450),
      )
          .tween(
            'footerY',
            Tween<double>(begin: 20, end: 0),
            curve: Curves.easeOutCubic,
          )
          .tween(
            'footerOpacity',
            Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
          );

    return PlayAnimationBuilder<Movie>(
      tween: animation,
      duration: animation.duration,
      builder: (context, value, child) {
        final scale = value.get('scale') as double;

        final opacity =
            (value.get('opacity') as double).clamp(0.0, 1.0);

        final headerX = value.get('headerX') as double;

        final headerOpacity =
            (value.get('headerOpacity') as double).clamp(0.0, 1.0);

        final footerY = value.get('footerY') as double;

        final footerOpacity =
            (value.get('footerOpacity') as double).clamp(0.0, 1.0);

        return Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale * (_isPressed ? 0.97 : 1.0),
            child: GestureDetector(
              onTapDown: (_) {
                setState(() => _isPressed = true);
              },
              onTapUp: (_) {
                setState(() => _isPressed = false);
              },
              onTapCancel: () {
                setState(() => _isPressed = false);
              },
              onTap: () {
                // أضف إجراء الضغط هنا إذا احتجت.
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: double.infinity,
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: const Border(
                    right: BorderSide(
                      color: AppColors.primary,
                      width: 4,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(
                        theme.brightness == Brightness.dark
                            ? 0.12
                            : 0.04,
                      ),
                      blurRadius: _isPressed ? 4 : 10,
                      offset: Offset(0, _isPressed ? 2 : 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // اسم اللاعب واسم الملعب
                    Opacity(
                      opacity: headerOpacity,
                      child: Transform.translate(
                        offset: Offset(headerX, 0),
                        child: ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 16),
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withOpacity(0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: FaIcon(
                                FontAwesomeIcons.user,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          title: Text(
                            widget.namePlayer,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                FaIcon(
                                  FontAwesomeIcons.futbol,
                                  size: 12,
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.55),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    widget.nameField,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // وقت الحجز والسعر
                    Opacity(
                      opacity: footerOpacity,
                      child: Transform.translate(
                        offset: Offset(0, footerY),
                        child: _buildTimerAndSale(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTimerAndSale(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          // وقت البداية والنهاية
          Expanded(
            child: Row(
              children: [
                const FaIcon(
                  FontAwesomeIcons.solidClock,
                  size: 14,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
              child: Text(
  '${_formatTime(widget.startTime)} - ${_formatTime(widget.endTime)}',
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: theme.textTheme.labelLarge?.copyWith(
    fontWeight: FontWeight.w600,
  ),
),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // السعر، مع دعم الأرقام الكبيرة
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      _formatPrice(widget.prise),
                      maxLines: 1,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.lightTertiary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'ر.ي',
                  maxLines: 1,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.lightTertiary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 6),
                const FaIcon(
                  FontAwesomeIcons.moneyBillWave,
                  size: 14,
                  color: AppColors.lightTertiary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
