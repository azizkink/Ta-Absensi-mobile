import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';

class Epic7StateIllustration extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color innerBgColor;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool fullWidthAction;

  const Epic7StateIllustration({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.innerBgColor,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.fullWidthAction = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 156,
            height: 156,
            child: CustomPaint(
              painter: _DashedOrbitPainter(),
              child: Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: innerBgColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.borderPrimary,
                      width: 1,
                    ),
                  ),
                  child: Icon(icon, size: 32, color: iconColor),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 22),
            SizedBox(
              width: fullWidthAction ? double.infinity : null,
              height: 48,
              child: ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  foregroundColor: AppColors.textWhite,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  actionLabel!,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DashedOrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 4;
    final paint = Paint()
      ..color = AppColors.borderPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const dashCount = 48;
    const step = (2 * math.pi) / dashCount;
    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * step;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        step * 0.5,
        false,
        paint,
      );
    }

    // Subtle decorative pastel dots matching Figma A12/A13/A14/C8/C9
    final dot1 = Offset(
      center.dx + radius * math.cos(-math.pi / 3.4),
      center.dy + radius * math.sin(-math.pi / 3.4),
    );
    final dot2 = Offset(
      center.dx + radius * math.cos(math.pi * 0.78),
      center.dy + radius * math.sin(math.pi * 0.78),
    );

    canvas.drawCircle(
      dot1,
      4.5,
      Paint()..color = AppColors.statusBgInfo,
    );
    canvas.drawCircle(
      dot2,
      4.5,
      Paint()..color = AppColors.kegiatanCardBg,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
