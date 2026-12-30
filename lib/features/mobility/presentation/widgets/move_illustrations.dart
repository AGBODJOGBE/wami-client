import 'package:flutter/material.dart';

/// Les six façons de partir, en petites illustrations de couleur.
enum MoveArt { moto, bus, box, meal, house, group }

/// Illustration dessinée en code (pas d'emoji : rendu identique partout).
class MoveIllustration extends StatelessWidget {
  const MoveIllustration(this.art, {super.key, this.size = 36});
  final MoveArt art;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(width: size, height: size * 0.9, child: CustomPaint(painter: _ArtPainter(art))),
    );
  }
}

/// Dessin sur une grille de 40 × 36, mise à l'échelle.
class _ArtPainter extends CustomPainter {
  _ArtPainter(this.art);
  final MoveArt art;

  static const _ink = Color(0xFF2B2B33);
  static const _glass = Color(0xFFBFE6F5);
  static const _light = Color(0xFFFFD45C);

  Paint _p(Color c) => Paint()..color = c;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40, size.height / 36);
    switch (art) {
      case MoveArt.moto:
        _moto(canvas);
      case MoveArt.bus:
        _bus(canvas);
      case MoveArt.box:
        _box(canvas);
      case MoveArt.meal:
        _meal(canvas);
      case MoveArt.house:
        _house(canvas);
      case MoveArt.group:
        _group(canvas);
    }
  }

  void _moto(Canvas c) {
    for (final x in [9.0, 31.0]) {
      c.drawCircle(Offset(x, 27), 6, _p(_ink));
      c.drawCircle(Offset(x, 27), 2.4, _p(const Color(0xFF9AA0A8)));
    }
    c.drawLine(const Offset(26, 21), const Offset(30, 9), Paint()
      ..color = const Color(0xFF3A3A44)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round);
    c.drawLine(const Offset(27.5, 9), const Offset(33.5, 9), Paint()
      ..color = const Color(0xFF3A3A44)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round);
    final body = Path()
      ..moveTo(5, 23)
      ..quadraticBezierTo(7, 15, 13, 15)
      ..lineTo(21, 15)
      ..quadraticBezierTo(24, 15, 25, 19)
      ..lineTo(30, 19)
      ..quadraticBezierTo(32, 19, 31, 22)
      ..lineTo(29, 26)
      ..lineTo(14, 26)
      ..quadraticBezierTo(8, 26, 5, 23)
      ..close();
    c.drawPath(body, _p(const Color(0xFFF0533A)));
    c.drawPath(
      Path()
        ..moveTo(9, 18)
        ..quadraticBezierTo(11, 16.5, 14, 16.5)
        ..lineTo(19, 16.5)
        ..lineTo(18, 18.5)
        ..lineTo(10, 19.5)
        ..close(),
      _p(const Color(0xFFFF8466)),
    );
    c.drawRRect(RRect.fromLTRBR(10, 11, 21, 15, const Radius.circular(2)), _p(const Color(0xFF3A2A2A)));
    c.drawCircle(const Offset(31.5, 13), 1.9, _p(_light));
  }

  void _bus(Canvas c) {
    c.drawRRect(RRect.fromLTRBR(8, 29, 13.5, 34, const Radius.circular(1.5)), _p(_ink));
    c.drawRRect(RRect.fromLTRBR(26.5, 29, 32, 34, const Radius.circular(1.5)), _p(_ink));
    c.drawRRect(RRect.fromLTRBR(6, 3, 34, 31, const Radius.circular(6)), _p(const Color(0xFFE9473A)));
    c.drawRRect(RRect.fromLTRBAndCorners(6, 3, 34, 8.5, topLeft: const Radius.circular(6), topRight: const Radius.circular(6)), _p(const Color(0xFFC7352B)));
    c.drawRRect(RRect.fromLTRBR(9, 10.5, 31, 20.5, const Radius.circular(3)), _p(_glass));
    c.drawLine(const Offset(12, 18.5), const Offset(17, 12.5), Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round);
    c.drawCircle(const Offset(11.5, 25.5), 2.2, _p(_light));
    c.drawCircle(const Offset(28.5, 25.5), 2.2, _p(_light));
    c.drawRRect(RRect.fromLTRBR(16, 24.5, 24, 26.8, const Radius.circular(1)), _p(const Color(0xFF9E2A22)));
    c.drawRRect(RRect.fromLTRBR(3.5, 11, 6, 16, const Radius.circular(1)), _p(_ink));
    c.drawRRect(RRect.fromLTRBR(34, 11, 36.5, 16, const Radius.circular(1)), _p(_ink));
  }

  void _box(Canvas c) {
    Path poly(List<Offset> pts) => Path()..addPolygon(pts, true);
    c.drawPath(poly(const [Offset(4, 11), Offset(20, 18), Offset(20, 34), Offset(4, 27)]), _p(const Color(0xFFC98A4B)));
    c.drawPath(poly(const [Offset(20, 18), Offset(36, 11), Offset(36, 27), Offset(20, 34)]), _p(const Color(0xFFAE703D)));
    c.drawPath(poly(const [Offset(20, 4), Offset(36, 11), Offset(20, 18), Offset(4, 11)]), _p(const Color(0xFFE8B67A)));
    c.drawPath(poly(const [Offset(10.5, 8.4), Offset(13.5, 7.1), Offset(29.5, 14.1), Offset(26.5, 15.4)]), _p(const Color(0xFFF6D7A8)));
    c.drawPath(poly(const [Offset(26.5, 15.4), Offset(29.5, 14.1), Offset(29.5, 19), Offset(26.5, 20.3)]), _p(const Color(0xFFD9A970)));
    c.drawPath(poly(const [Offset(7, 20), Offset(13, 22.6), Offset(13, 26.6), Offset(7, 24)]), _p(const Color(0xFFF3E6D3)));
  }

  void _meal(Canvas c) {
    // vapeur
    final steam = Paint()
      ..color = const Color(0xFFB9BEC7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (final x in [15.0, 20.0, 25.0]) {
      c.drawPath(
        Path()
          ..moveTo(x, 7)
          ..quadraticBezierTo(x - 1.6, 5, x, 3.5)
          ..quadraticBezierTo(x + 1.6, 2, x, 0.5),
        steam,
      );
    }
    // riz et sauce
    c.drawPath(
      Path()
        ..moveTo(6, 19)
        ..quadraticBezierTo(8, 9, 20, 9)
        ..quadraticBezierTo(32, 9, 34, 19)
        ..close(),
      _p(const Color(0xFFF7F1E3)),
    );
    c.drawPath(
      Path()
        ..moveTo(17, 19)
        ..quadraticBezierTo(20, 11, 27, 11.5)
        ..quadraticBezierTo(32, 13, 33, 19)
        ..close(),
      _p(const Color(0xFFE8622C)),
    );
    c.drawCircle(const Offset(24, 15), 1.3, _p(const Color(0xFFB8401A)));
    c.drawCircle(const Offset(28.5, 16.5), 1.1, _p(const Color(0xFFB8401A)));
    c.drawOval(const Rect.fromLTWH(11, 12, 5, 2.6), _p(const Color(0xFF5BAE5B)));
    // bol
    c.drawRRect(RRect.fromLTRBR(15, 31, 25, 34, const Radius.circular(1.2)), _p(const Color(0xFFD9BE93)));
    c.drawPath(
      Path()
        ..moveTo(3, 18.5)
        ..lineTo(37, 18.5)
        ..quadraticBezierTo(36, 32, 20, 32)
        ..quadraticBezierTo(4, 32, 3, 18.5)
        ..close(),
      _p(const Color(0xFFF1DDBA)),
    );
    c.drawRRect(RRect.fromLTRBR(2.5, 17.5, 37.5, 20.5, const Radius.circular(1.5)), _p(const Color(0xFFE2C79C)));
  }

  void _house(Canvas c) {
    c.drawRect(const Rect.fromLTRB(26.5, 5, 30.5, 14), _p(const Color(0xFFB9402B)));
    c.drawRect(const Rect.fromLTRB(8, 16, 32, 33), _p(const Color(0xFFF4E1C1)));
    c.drawRect(const Rect.fromLTRB(8, 30.5, 32, 33), _p(const Color(0xFFE2C9A0)));
    c.drawPath(
      Path()
        ..moveTo(3, 18.5)
        ..lineTo(20, 4)
        ..lineTo(37, 18.5)
        ..lineTo(34, 19.5)
        ..lineTo(20, 8)
        ..lineTo(6, 19.5)
        ..close(),
      _p(const Color(0xFFE9563A)),
    );
    c.drawRRect(RRect.fromLTRBAndCorners(17, 23, 23, 33, topLeft: const Radius.circular(3), topRight: const Radius.circular(3)), _p(const Color(0xFF8A5A36)));
    c.drawCircle(const Offset(21.6, 28.5), 0.8, _p(_light));
    c.drawRRect(RRect.fromLTRBR(10.5, 20.5, 15, 25, const Radius.circular(1)), _p(_glass));
    c.drawRRect(RRect.fromLTRBR(25, 20.5, 29.5, 25, const Radius.circular(1)), _p(_glass));
  }

  void _group(Canvas c) {
    const skin = Color(0xFFA86B45);
    c.drawRRect(RRect.fromLTRBAndCorners(4, 18, 22, 33, topLeft: const Radius.circular(9), topRight: const Radius.circular(9)), _p(const Color(0xFF2FA79A)));
    c.drawCircle(const Offset(13, 11), 5.2, _p(skin));
    c.drawRRect(RRect.fromLTRBAndCorners(16, 21, 36, 35, topLeft: const Radius.circular(10), topRight: const Radius.circular(10)), _p(const Color(0xFFF2763A)));
    c.drawCircle(const Offset(26, 14), 5.6, _p(const Color(0xFF8E5535)));
  }

  @override
  bool shouldRepaint(_ArtPainter old) => old.art != art;
}
