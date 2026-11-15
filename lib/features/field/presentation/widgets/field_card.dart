import 'package:adminplayzone/core/theme/app_colors.dart';
import 'package:adminplayzone/features/field/domain/entities/field_entity.dart';
import 'package:flutter/material.dart';
import 'package:simple_animations/simple_animations.dart';

class FieldCard extends StatelessWidget {
  final FieldEntity field;
  final VoidCallback? onEdit;

  const FieldCard({
    super.key,
    required this.field,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final tween = MovieTween()
      ..scene(
        begin: const Duration(milliseconds: 0),
        duration: const Duration(milliseconds: 550),
      )
          .tween(
            'cardScale',
            Tween<double>(begin: 0.90, end: 1.0),
            curve: Curves.easeOutBack,
          )
          .tween(
            'cardOpacity',
            Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
          )
      ..scene(
        begin: const Duration(milliseconds: 100),
        duration: const Duration(milliseconds: 600),
      )
          .tween(
            'imageOpacity',
            Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
          )
          .tween(
            'imageScale',
            Tween<double>(begin: 0.95, end: 1.0),
            curve: Curves.easeOutCubic,
          )
          .tween(
            'imageY',
            Tween<double>(begin: 20.0, end: 0.0),
            curve: Curves.easeOutCubic,
          )
      ..scene(
        begin: const Duration(milliseconds: 350),
        duration: const Duration(milliseconds: 400),
      )
          .tween(
            'badgesOpacity',
            Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
          )
          .tween(
            'badgesY',
            Tween<double>(begin: -10.0, end: 0.0),
            curve: Curves.easeOutBack,
          )
      ..scene(
        begin: const Duration(milliseconds: 500),
        duration: const Duration(milliseconds: 500),
      )
          .tween(
            'titleOpacity',
            Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
          )
          .tween(
            'titleX',
            Tween<double>(begin: 15.0, end: 0.0),
            curve: Curves.easeOutCubic,
          )
      ..scene(
        begin: const Duration(milliseconds: 650),
        duration: const Duration(milliseconds: 500),
      )
          .tween(
            'descriptionOpacity',
            Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
          )
          .tween(
            'descriptionY',
            Tween<double>(begin: 12.0, end: 0.0),
            curve: Curves.easeOutCubic,
          );

    return PlayAnimationBuilder<Movie>(
      tween: tween,
      duration: tween.duration,
      builder: (context, value, child) {
        final cardScale = value.get('cardScale') as double;

        final cardOpacity =
            (value.get('cardOpacity') as double).clamp(0.0, 1.0);

        final imageOpacity =
            (value.get('imageOpacity') as double).clamp(0.0, 1.0);

        final badgesOpacity =
            (value.get('badgesOpacity') as double).clamp(0.0, 1.0);

        final titleOpacity =
            (value.get('titleOpacity') as double).clamp(0.0, 1.0);

        final descriptionOpacity =
            (value.get('descriptionOpacity') as double).clamp(0.0, 1.0);

        final imageScale = value.get('imageScale') as double;
        final imageY = value.get('imageY') as double;
        final badgesY = value.get('badgesY') as double;
        final titleX = value.get('titleX') as double;
        final descriptionY = value.get('descriptionY') as double;

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          child: Opacity(
            opacity: cardOpacity,
            child: Transform.scale(
              scale: cardScale,
              child: Card(
                clipBehavior: Clip.antiAlias,
                elevation: 3,
                shadowColor: Colors.black.withOpacity(0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ==============================
                      // الصورة + الشارة
                      // ==============================
                      Stack(
                        children: [
                          Opacity(
                            opacity: imageOpacity,
                            child: Transform.translate(
                              offset: Offset(0, imageY),
                              child: Transform.scale(
                                scale: imageScale,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 210,
                                    child: field.imageUrl.isNotEmpty
                                        ? Image.network(
                                            field.imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return _buildPlaceholder();
                                            },
                                            loadingBuilder: (
                                              context,
                                              child,
                                              loadingProgress,
                                            ) {
                                              if (loadingProgress == null) {
                                                return child;
                                              }

                                              return const Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              );
                                            },
                                          )
                                        : _buildPlaceholder(),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // حالة الملعب
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Opacity(
                              opacity: badgesOpacity,
                              child: Transform.translate(
                                offset: Offset(0, badgesY),
                                child: _StatusBadge(
                                  text: field.isActive
                                      ? 'نشط'
                                      : 'غير نشط',
                                  color: field.isActive
                                      ? Theme.of(context)
                                          .colorScheme
                                          .primary
                                      : Colors.red,
                                  icon: Icons.circle,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // ==============================
                      // اسم الملعب
                      // ==============================
                      Opacity(
                        opacity: titleOpacity,
                        child: Transform.translate(
                          offset: Offset(titleX, 0),
                          child: Text(
                            field.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // ==============================
                      // الوصف
                      // ==============================
                      if (field.description != null &&
                          field.description!.trim().isNotEmpty)
                        Opacity(
                          opacity: descriptionOpacity,
                          child: Transform.translate(
                            offset: Offset(0, descriptionY),
                            child: Text(
                              field.description!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium,
                            ),
                          ),
                        ),

                      const SizedBox(height: 14),

                      // ==============================
                      // السعر
                      // ==============================
                      _InfoRow(
                        icon: Icons.payments_outlined,
                        title: 'السعر',
                        value:
                            '${_formatNumber(field.pricePerHour)} ريال / ساعة',
                      ),

                      const SizedBox(height: 10),

                      // ==============================
                      // أوقات العمل
                      // ==============================
                      _InfoRow(
                        icon: Icons.access_time_rounded,
                        title: 'أوقات العمل',
                        value:
                            '${field.openingTime} - ${field.closingTime}',
                      ),

                      const SizedBox(height: 10),

                      // ==============================
                      // أيام العمل
                      // ==============================
                      _InfoRow(
                        icon: Icons.calendar_month_outlined,
                        title: 'أيام العمل',
                        value: _formatWorkingDays(field.workingDays),
                      ),

                      // ==============================
                      // العنوان
                      // ==============================
                      if (field.address != null &&
                          field.address!.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.location_on_outlined,
                          title: 'العنوان',
                          value: field.address!,
                        ),
                      ],

                      // ==============================
                      // الهاتف
                      // ==============================
                      if (field.phone != null &&
                          field.phone!.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.phone_outlined,
                          title: 'الهاتف',
                          value: field.phone!,
                        ),
                      ],

                      const SizedBox(height: 16),

                      // ==============================
                      // زر التعديل
                      // ==============================
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 20,
                          ),
                          label: const Text(
                            'تعديل الملعب',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.lightSurface,
      child: const Center(
        child: Icon(
          Icons.sports_soccer,
          size: 60,
          color: Colors.grey,
        ),
      ),
    );
  }

  String _formatNumber(double number) {
    if (number == number.roundToDouble()) {
      return number.toInt().toString();
    }

    return number.toString();
  }

  String _formatWorkingDays(List<int> days) {
    if (days.isEmpty) {
      return 'لا توجد أيام محددة';
    }

    const names = {
      1: 'السبت',
      2: 'الأحد',
      3: 'الإثنين',
      4: 'الثلاثاء',
      5: 'الأربعاء',
      6: 'الخميس',
      7: 'الجمعة',
    };

    return days
        .map((day) => names[day])
        .where((name) => name != null)
        .join('، ');
  }
}

// ============================================================
// صف معلومات
// ============================================================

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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 21,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: [
                TextSpan(
                  text: '$title: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: value,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// Badge
// ============================================================

class _StatusBadge extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;

  const _StatusBadge({
    required this.text,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
