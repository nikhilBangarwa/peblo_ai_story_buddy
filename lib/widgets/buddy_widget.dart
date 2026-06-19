import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../utils/app_theme.dart';

/// Cute AI robot buddy placeholder drawn with Flutter primitives.
/// Switches to a happy expression when the quiz is answered correctly.
class BuddyWidget extends StatelessWidget {
  const BuddyWidget({super.key, required this.isHappy});

  final bool isHappy;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: 140,
        width: 140,
        child: CustomPaint(
          painter: _BuddyPainter(isHappy: isHappy),
        ),
      )
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .moveY(
            begin: 0,
            end: -8,
            duration: 1800.ms,
            curve: Curves.easeInOut,
          ),
    );
  }
}

class _BuddyPainter extends CustomPainter {
  _BuddyPainter({required this.isHappy});

  final bool isHappy;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center.translate(0, 8),
        width: size.width * 0.72,
        height: size.height * 0.68,
      ),
      const Radius.circular(24),
    );

    // Soft shadow
    canvas.drawShadow(
      Path()..addRRect(bodyRect),
      Colors.black26,
      8,
      false,
    );

    // Body gradient
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF90CAF9), Color(0xFF7C4DFF)],
      ).createShader(bodyRect.outerRect);
    canvas.drawRRect(bodyRect, bodyPaint);

    // Antenna
    final antennaPaint = Paint()
      ..color = AppTheme.primaryYellow
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx, center.dy - size.height * 0.28),
      Offset(center.dx, center.dy - size.height * 0.42),
      antennaPaint,
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy - size.height * 0.44),
      8,
      Paint()..color = AppTheme.primaryPink,
    );

    // Face panel
    final faceRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center.translate(0, 4),
        width: size.width * 0.52,
        height: size.height * 0.36,
      ),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      faceRect,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );

    // Eyes
    final eyeY = center.dy - 2;
    final leftEye = Offset(center.dx - 18, eyeY);
    final rightEye = Offset(center.dx + 18, eyeY);

    if (isHappy) {
      _drawHappyEye(canvas, leftEye);
      _drawHappyEye(canvas, rightEye);
    } else {
      canvas.drawCircle(leftEye, 7, Paint()..color = AppTheme.textDark);
      canvas.drawCircle(rightEye, 7, Paint()..color = AppTheme.textDark);
      canvas.drawCircle(
        leftEye.translate(2, -2),
        2.5,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        rightEye.translate(2, -2),
        2.5,
        Paint()..color = Colors.white,
      );
    }

    // Mouth
    final mouthPath = Path();
    if (isHappy) {
      mouthPath.addArc(
        Rect.fromCenter(center: center.translate(0, 18), width: 28, height: 16),
        0,
        3.14,
      );
    } else {
      mouthPath.addOval(
        Rect.fromCenter(center: center.translate(0, 20), width: 10, height: 10),
      );
    }
    canvas.drawPath(
      mouthPath,
      Paint()
        ..color = AppTheme.primaryPink
        ..style = isHappy ? PaintingStyle.stroke : PaintingStyle.fill
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // Cheek blush when happy
    if (isHappy) {
      final blush = Paint()..color = AppTheme.primaryPink.withValues(alpha: 0.35);
      canvas.drawCircle(center.translate(-32, 14), 8, blush);
      canvas.drawCircle(center.translate(32, 14), 8, blush);
    }
  }

  void _drawHappyEye(Canvas canvas, Offset center) {
    final path = Path()
      ..moveTo(center.dx - 8, center.dy)
      ..quadraticBezierTo(center.dx, center.dy - 10, center.dx + 8, center.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.textDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _BuddyPainter oldDelegate) =>
      oldDelegate.isHappy != isHappy;
}
