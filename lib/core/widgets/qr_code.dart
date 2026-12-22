import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Code QR de DÉMONSTRATION (motif pseudo-aléatoire stable à partir de [data]).
///
/// À remplacer par un vrai encodeur (paquet `qr_flutter`, à valider) quand
/// le serveur fournira le contenu signé du billet.
class DemoQrCode extends StatelessWidget {
  const DemoQrCode({super.key, required this.data, this.size = 180});
  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Code QR du billet',
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: CustomPaint(size: Size.square(size), painter: _QrPainter(data.hashCode)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.seed);
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 25;
    final cell = size.width / n;
    final ink = Paint()..color = const Color(0xFF14213D);
    final white = Paint()..color = Colors.white;
    final rnd = math.Random(seed);
    bool finder(int x, int y) => (x < 8 && y < 8) || (x > n - 9 && y < 8) || (x < 8 && y > n - 9);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (finder(x, y)) continue;
        if (rnd.nextDouble() < .48) canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), ink);
      }
    }
    for (final (fx, fy) in [(0, 0), (n - 7, 0), (0, n - 7)]) {
      canvas.drawRect(Rect.fromLTWH(fx * cell, fy * cell, 7 * cell, 7 * cell), ink);
      canvas.drawRect(Rect.fromLTWH((fx + 1) * cell, (fy + 1) * cell, 5 * cell, 5 * cell), white);
      canvas.drawRect(Rect.fromLTWH((fx + 2) * cell, (fy + 2) * cell, 3 * cell, 3 * cell), ink);
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.seed != seed;
}
