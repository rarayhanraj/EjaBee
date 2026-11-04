import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';

/// Vector Bee Mascot conforming to docs/DESIGN.md & FigCraft home_screen.png
class BeeMascot extends StatelessWidget {
  final double size;

  const BeeMascot({
    super.key,
    this.size = 100.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    return CustomPaint(
      size: Size(size, size),
      painter: _BeeMascotPainter(
        bodyColor: colorScheme.primary,
        stripeColor: themeExt.mascotStripeColor,
        wingColor: themeExt.mascotWingColor,
        eyeShineColor: colorScheme.onPrimary,
        badgeBg: themeExt.mascotBadgeBg,
        badgeFg: themeExt.mascotBadgeFg,
      ),
    );
  }
}

class _BeeMascotPainter extends CustomPainter {
  final Color bodyColor;
  final Color stripeColor;
  final Color wingColor;
  final Color eyeShineColor;
  final Color badgeBg;
  final Color badgeFg;

  _BeeMascotPainter({
    required this.bodyColor,
    required this.stripeColor,
    required this.wingColor,
    required this.eyeShineColor,
    required this.badgeBg,
    required this.badgeFg,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 100.0;
    canvas.save();
    canvas.scale(scale, scale);

    // 1. Wings (behind body)
    final wingPaint = Paint()
      ..color = wingColor
      ..style = PaintingStyle.fill;

    // Left Wing
    canvas.save();
    canvas.translate(38, 30);
    canvas.rotate(-math.pi / 7);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 0), width: 22, height: 32),
      wingPaint,
    );
    canvas.restore();

    // Right Wing
    canvas.save();
    canvas.translate(62, 30);
    canvas.rotate(math.pi / 7);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 0), width: 22, height: 32),
      wingPaint,
    );
    canvas.restore();

    // 2. Antennae
    final antennaPaint = Paint()
      ..color = stripeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = stripeColor
      ..style = PaintingStyle.fill;

    // Left Antenna
    final leftAntennaPath = Path()
      ..moveTo(42, 35)
      ..quadraticBezierTo(32, 22, 28, 25);
    canvas.drawPath(leftAntennaPath, antennaPaint);
    canvas.drawCircle(const Offset(28, 25), 2.2, dotPaint);

    // Right Antenna
    final rightAntennaPath = Path()
      ..moveTo(58, 35)
      ..quadraticBezierTo(68, 22, 72, 25);
    canvas.drawPath(rightAntennaPath, antennaPaint);
    canvas.drawCircle(const Offset(72, 25), 2.2, dotPaint);

    // 3. Stinger (bottom)
    final stingerPath = Path()
      ..moveTo(46, 75)
      ..lineTo(54, 75)
      ..lineTo(50, 83)
      ..close();
    canvas.drawPath(stingerPath, dotPaint);

    // 4. Bee Body
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 32, 52, 46),
      const Radius.circular(23),
    );

    final bodyPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;

    canvas.drawRRect(bodyRect, bodyPaint);

    // Clip stripes to body
    canvas.save();
    canvas.clipRRect(bodyRect);

    final stripePaint = Paint()
      ..color = stripeColor
      ..style = PaintingStyle.fill;

    // 3 Horizontal Stripes
    canvas.drawRect(const Rect.fromLTWH(20, 47, 60, 6.5), stripePaint);
    canvas.drawRect(const Rect.fromLTWH(20, 58, 60, 6.5), stripePaint);
    canvas.drawRect(const Rect.fromLTWH(20, 69, 60, 6.5), stripePaint);

    canvas.restore();

    // 5. Face Details (Eyes & Smile)
    final eyePaint = Paint()
      ..color = stripeColor
      ..style = PaintingStyle.fill;

    final eyeShinePaint = Paint()
      ..color = eyeShineColor
      ..style = PaintingStyle.fill;

    // Left Eye
    canvas.drawCircle(const Offset(40, 42), 2.8, eyePaint);
    canvas.drawCircle(const Offset(39.2, 41.2), 1.0, eyeShinePaint);

    // Right Eye
    canvas.drawCircle(const Offset(60, 42), 2.8, eyePaint);
    canvas.drawCircle(const Offset(59.2, 41.2), 1.0, eyeShinePaint);

    // Cute Smile
    final smilePaint = Paint()
      ..color = stripeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final smilePath = Path()
      ..moveTo(47, 44.5)
      ..quadraticBezierTo(50, 47.5, 53, 44.5);
    canvas.drawPath(smilePath, smilePaint);

    // 6. Side Mint Circle Badge (from FigCraft image)
    final badgePaint = Paint()
      ..color = badgeBg
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(78, 64), 11, badgePaint);

    // Inner chevron arrow inside mint circle
    final chevronPaint = Paint()
      ..color = badgeFg
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final chevronPath = Path()
      ..moveTo(80, 60)
      ..lineTo(76.5, 64)
      ..lineTo(80, 68);
    canvas.drawPath(chevronPath, chevronPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BeeMascotPainter oldDelegate) {
    return oldDelegate.bodyColor != bodyColor ||
        oldDelegate.stripeColor != stripeColor ||
        oldDelegate.wingColor != wingColor ||
        oldDelegate.eyeShineColor != eyeShineColor ||
        oldDelegate.badgeBg != badgeBg ||
        oldDelegate.badgeFg != badgeFg;
  }
}
