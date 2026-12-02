import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';

class WallosLogo extends StatelessWidget {
  const WallosLogo({this.height = 30, this.showWordmark = true, super.key});

  final double height;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        CustomPaint(
          size: Size(height * 1.15, height),
          painter: _WallosMarkPainter(mainColor: w.main, accentColor: w.accent),
        ),
        if (showWordmark) ...<Widget>[
          const SizedBox(width: 8),
          Text(
            'Wallos',
            style: TextStyle(
              color: w.text,
              fontSize: height * 0.72,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              height: 1.0,
            ),
          ),
        ],
      ],
    );
  }
}

class _WallosMarkPainter extends CustomPainter {
  const _WallosMarkPainter({
    required this.mainColor,
    required this.accentColor,
  });

  final Color mainColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final leftWing = Path()
      ..moveTo(w * 0.08, h * 0.14)
      ..lineTo(w * 0.28, h * 0.14)
      ..lineTo(w * 0.44, h * 0.66)
      ..lineTo(w * 0.56, h * 0.34)
      ..lineTo(w * 0.66, h * 0.66)
      ..lineTo(w * 0.46, h * 0.88)
      ..lineTo(w * 0.31, h * 0.88)
      ..close();

    final rightWing = Path()
      ..moveTo(w * 0.72, h * 0.14)
      ..lineTo(w * 0.92, h * 0.14)
      ..lineTo(w * 0.70, h * 0.88)
      ..lineTo(w * 0.54, h * 0.88)
      ..lineTo(w * 0.48, h * 0.68)
      ..close();

    canvas.drawPath(
      rightWing,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      leftWing,
      Paint()
        ..color = mainColor
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_WallosMarkPainter oldDelegate) {
    return oldDelegate.mainColor != mainColor ||
        oldDelegate.accentColor != accentColor;
  }
}
