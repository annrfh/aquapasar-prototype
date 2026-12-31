import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';

/// Decorative scalloped edge rendered below the teal [AppHeader].
///
/// Mirrors the mockup's repeating radial scallop:
/// `18 px` height, `39 px` period, colour `#0A545B`.
class ScallopEdge extends StatelessWidget {
  const ScallopEdge({
    super.key,
    this.color = AppColors.tealEnd,
    this.height = AppMetrics.scallopHeight,
    this.period = AppMetrics.scallopPeriod,
  });

  final Color color;
  final double height;
  final double period;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ClipRect(
        child: CustomPaint(
          painter: ScallopEdgePainter(color: color, period: period),
        ),
      ),
    );
  }
}

/// Paints repeating downward-facing semicircles across the top edge.
class ScallopEdgePainter extends CustomPainter {
  const ScallopEdgePainter({
    required this.color,
    this.period = AppMetrics.scallopPeriod,
  });

  final Color color;
  final double period;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || period <= 0) {
      return;
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final radius = period / 2;
    final drawRadius = radius.clamp(0.0, size.height);
    // Start slightly before x = 0 so the edge stays filled symmetrically.
    final count = (size.width / period).ceil() + 1;
    final centerY = 0.0;

    for (var i = 0; i < count; i++) {
      final centerX = i * period + radius;
      canvas.drawCircle(
        Offset(centerX, centerY),
        radius > size.height ? size.height : drawRadius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ScallopEdgePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.period != period;
  }
}
