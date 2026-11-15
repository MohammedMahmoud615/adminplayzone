
import 'dart:math' as math;
import 'package:flutter/material.dart';

class FootballStagesPage extends StatelessWidget {
  const FootballStagesPage({super.key});

  static const Color navy = Color(0xFF07358B);
  static const Color blue = Color(0xFF0875FF);
  static const Color gold = Color(0xFFFFB52E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061A36),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: AspectRatio(
              aspectRatio: 0.92,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final height = constraints.maxHeight;
                  final stageSize = width * 0.145;

                  // مواقع المراحل بالترتيب على المسار
                  final positions = <Offset>[
                    const Offset(0.10, 0.35),
                    const Offset(0.28, 0.25),
                    const Offset(0.47, 0.25),
                    const Offset(0.67, 0.25),
                    const Offset(0.84, 0.25),
                    const Offset(0.93, 0.40),
                    const Offset(0.93, 0.60),
                    const Offset(0.80, 0.75),
                    const Offset(0.55, 0.75),
                    const Offset(0.30, 0.75),
                    const Offset(0.10, 0.65),
                  ];

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: FootballPitchPainter(),
                          ),
                        ),

                        // عنوان المسار
                        Positioned(
                          top: height * 0.33,
                          left: 0,
                          right: 0,
                          child: Column(
                            children: [
                              const Icon(
                                Icons.sports_soccer,
                                color: Colors.white,
                                size: 38,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'طريق البطولة',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                  shadows: const [
                                    Shadow(
                                      color: Colors.black45,
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'أكمل المراحل لتحصل على المكافأة',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // دوائر المراحل
                        for (int i = 0; i < positions.length; i++)
                          Positioned(
                            left: width * positions[i].dx - stageSize / 2,
                            top: height * positions[i].dy - stageSize / 2,
                            width: stageSize,
                            height: stageSize,
                            child: _buildStage(i + 1),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStage(int number) {
    final isReward = number == 11;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isReward ? gold : Colors.white,
        border: Border.all(
          color: isReward ? const Color(0xFFFFE6A3) : blue,
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (isReward ? gold : blue).withValues(alpha: 0.45),
            blurRadius: isReward ? 16 : 9,
            spreadRadius: isReward ? 2 : 0,
          ),
          const BoxShadow(
            color: Colors.black38,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isReward ? const Color(0xFFFFF4D5) : Colors.white,
          border: Border.all(
            color: isReward ? gold : const Color(0xFFB8D5FF),
            width: 1.3,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isReward)
                  const Icon(
                    Icons.workspace_premium_rounded,
                    color: Color(0xFFB77900),
                    size: 18,
                  )
                else
                  const Icon(
                    Icons.sports_soccer_rounded,
                    color: navy,
                    size: 15,
                  ),
                Text(
                  '$number',
                  style: TextStyle(
                    fontSize: 23,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    color: isReward ? const Color(0xFF9C5700) : navy,
                  ),
                ),
                Text(
                  isReward ? 'مكافأة' : 'المرحلة',
                  style: TextStyle(
                    fontSize: 9,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: isReward ? const Color(0xFF9C5700) : navy,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FootballPitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // أرضية الملعب
    final grassPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF20A84D),
          Color(0xFF08712D),
          Color(0xFF15923C),
          Color(0xFF075B29),
        ],
      ).createShader(rect);

    canvas.drawRect(rect, grassPaint);

    // خطوط العشب
    for (int i = 0; i < 8; i++) {
      final paint = Paint()
        ..color = i.isEven
            ? Colors.white.withValues(alpha: 0.035)
            : Colors.black.withValues(alpha: 0.035);

      canvas.drawRect(
        Rect.fromLTWH(
          size.width * i / 8,
          0,
          size.width / 8,
          size.height,
        ),
        paint,
      );
    }

    // خطوط الملعب
    final fieldPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final margin = size.width * 0.045;

    canvas.drawRect(
      Rect.fromLTWH(
        margin,
        margin,
        size.width - margin * 2,
        size.height - margin * 2,
      ),
      fieldPaint,
    );

    canvas.drawLine(
      Offset(size.width / 2, margin),
      Offset(size.width / 2, size.height - margin),
      fieldPaint,
    );

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.15,
      fieldPaint,
    );

    // مناطق الجزاء
    final boxWidth = size.width * 0.14;
    final boxHeight = size.height * 0.17;

    canvas.drawRect(
      Rect.fromLTWH(
        margin,
        size.height / 2 - boxHeight / 2,
        boxWidth,
        boxHeight,
      ),
      fieldPaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        size.width - margin - boxWidth,
        size.height / 2 - boxHeight / 2,
        boxWidth,
        boxHeight,
      ),
      fieldPaint,
    );

    // المسار الأزرق الدائري
    final trackRect = Rect.fromLTWH(
      size.width * 0.035,
      size.height * 0.25,
      size.width * 0.93,
      size.height * 0.50,
    );

    final track = RRect.fromRectAndRadius(
      trackRect,
      Radius.circular(size.height * 0.24),
    );

    // توهج خلف المسار
    canvas.drawRRect(
      track,
      Paint()
        ..color = const Color(0xFF1687FF).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.105
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // الحافة الخارجية
    canvas.drawRRect(
      track,
      Paint()
        ..color = const Color(0xFF04245E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.078,
    );

    // الخط الأزرق الرئيسي
    canvas.drawRRect(
      track,
      Paint()
        ..color = const Color(0xFF0875FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.060,
    );

    // خط أبيض متقطع داخل المسار
    final dashedPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final path = Path()..addRRect(track);

    for (final metric in path.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        final end = math.min(distance + 7, metric.length);

        canvas.drawPath(
          metric.extractPath(distance, end),
          dashedPaint,
        );

        distance += 15;
      }
    }
  }

  @override
  bool shouldRepaint(covariant FootballPitchPainter oldDelegate) => false;
}
