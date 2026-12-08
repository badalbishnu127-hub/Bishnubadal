import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// AMBULINK mark: a red rounded square with a white medical cross and a
/// heartbeat line running through it. Drawn in code so it's crisp at any size.
class AmbulinkLogo extends StatelessWidget {
  const AmbulinkLogo({super.key, this.size = 56, this.inverted = false});
  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'AMBULINK logo',
      child: CustomPaint(size: Size.square(size), painter: _LogoPainter(inverted: inverted)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.inverted});
  final bool inverted;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final bg = Paint()..color = inverted ? Colors.white : AppColors.red;
    final fg = inverted ? AppColors.red : Colors.white;
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * 0.26)), bg);

    // Cross.
    final arm = s * 0.2;
    final len = s * 0.56;
    final c = Offset(s / 2, s / 2);
    final cross = Paint()..color = fg;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: arm, height: len), Radius.circular(s * 0.04)),
      cross,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: len, height: arm), Radius.circular(s * 0.04)),
      cross,
    );

    // Heartbeat line across the cross, in the background colour.
    final pulse = Paint()
      ..color = inverted ? Colors.white : AppColors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final y = s / 2;
    final path = Path()
      ..moveTo(s * 0.26, y)
      ..lineTo(s * 0.40, y)
      ..lineTo(s * 0.45, y - s * 0.12)
      ..lineTo(s * 0.52, y + s * 0.14)
      ..lineTo(s * 0.57, y - s * 0.05)
      ..lineTo(s * 0.60, y)
      ..lineTo(s * 0.74, y);
    canvas.drawPath(path, pulse);
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) => old.inverted != inverted;
}

class AmbulinkWordmark extends StatelessWidget {
  const AmbulinkWordmark({super.key, this.size = 26, this.color = AppColors.navy, this.showTagline = false});
  final double size;
  final Color color;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(children: [
            TextSpan(text: 'AMBU', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w900)),
            TextSpan(text: 'LINK', style: TextStyle(color: color, fontWeight: FontWeight.w900)),
          ]),
          style: TextStyle(fontSize: size, letterSpacing: 1.2),
        ),
        if (showTagline)
          Text(
            'Every Second Saves a Life.',
            style: TextStyle(fontSize: size * 0.45, color: color.withValues(alpha: 0.7), fontWeight: FontWeight.w500),
          ),
      ],
    );
  }
}
