import 'dart:math' as math;
import 'dart:ui' show Offset;

/// Chronologie et géométrie de l'intro animée (reprise exacte du prototype).
///
/// Le trajet de la moto est le symbole WAMI agrandi 1,3 fois : à la fin, la
/// trace orange EST le logo. Toutes les durées sont en secondes.
abstract final class IntroTimeline {
  /// Points du W (repère « monde »).
  static const points = [Offset(34, 47), Offset(81, 164), Offset(130, 81), Offset(179, 164), Offset(226, 47)];

  static const total = 4.4; // fin de l'intro, passage à l'écran suivant
  static const rideStart = 0.35;
  static const rideEnd = 2.95;
  static const settle = 3.6; // logo posé
  static const wordStart = 3.25; // lettres W, A, M, I (70 ms d'écart)
  static const taglineStart = 3.75;

  static const startScale = 2.7;
  static const endRideScale = 2.0;
  static const finalScale = 0.9;
  static const logoCenter = Offset(130, 105);

  /// Épaisseur du tracé = épaisseur du logo (26 × 1,3).
  static const trailWidth = 33.8;
  static const roadWidth = 46.0;

  static final List<double> _lengths = [
    for (var i = 0; i < points.length - 1; i++) (points[i + 1] - points[i]).distance,
  ];
  static final double length = _lengths.fold(0.0, (a, b) => a + b);

  /// Fractions du trajet où se trouvent les virages.
  static final List<double> corners = () {
    var acc = 0.0;
    final out = <double>[0];
    for (final l in _lengths) {
      acc += l;
      out.add(acc / length);
    }
    return out;
  }();

  /// Cap de chaque segment, en radians (0 = vers le haut, sens horaire).
  static final List<double> headings = [
    for (var i = 0; i < points.length - 1; i++)
      math.atan2(points[i + 1].dx - points[i].dx, -(points[i + 1].dy - points[i].dy)),
  ];

  /// Avancement du trajet (0 → 1) à l'instant [t].
  static double ride(double t) => ((t - rideStart) / (rideEnd - rideStart)).clamp(0.0, 1.0);

  /// Position sur le W pour un avancement [f].
  static Offset positionAt(double f) {
    // Aux deux bouts, le point exact : l'interpolation laisserait un reste
    // d'arrondi et la moto ne se poserait pas pile sur le logo.
    if (f <= 0) return points.first;
    if (f >= 1) return points.last;
    final d = f * length;
    var acc = 0.0;
    for (var i = 0; i < _lengths.length; i++) {
      if (d <= acc + _lengths[i] || i == _lengths.length - 1) {
        final u = ((d - acc) / _lengths[i]).clamp(0.0, 1.0);
        return Offset.lerp(points[i], points[i + 1], u)!;
      }
      acc += _lengths[i];
    }
    return points.last;
  }

  /// Cap de la moto, adouci dans les virages (±1,6 % du trajet).
  static double headingAt(double f) {
    const w = 0.016;
    for (var k = 1; k < corners.length - 1; k++) {
      final c = corners[k];
      if (f > c - w && f < c + w) {
        final u = (f - (c - w)) / (2 * w);
        return _lerpAngle(headings[k - 1], headings[k], u);
      }
    }
    var seg = 0;
    while (seg < headings.length - 1 && f > corners[seg + 1]) {
      seg++;
    }
    return headings[seg];
  }

  static double _lerpAngle(double a, double b, double u) {
    var d = b - a;
    while (d > math.pi) {
      d -= 2 * math.pi;
    }
    while (d < -math.pi) {
      d += 2 * math.pi;
    }
    return a + d * u;
  }

  /// Caméra à l'instant [t] : point du monde au centre de l'écran, et zoom.
  static (Offset focus, double scale) camera(double t) {
    if (t <= rideEnd) {
      final f = ride(t);
      return (positionAt(f), startScale + (endRideScale - startScale) * f);
    }
    final u = _easeInOut(((t - rideEnd) / (settle - rideEnd)).clamp(0.0, 1.0));
    return (Offset.lerp(points.last, logoCenter, u)!, endRideScale + (finalScale - endRideScale) * u);
  }

  /// Opacité du plan de ville : apparaît, puis s'efface quand le logo se pose.
  static double mapOpacity(double t) {
    if (t < 0.3) return t / 0.3;
    if (t < rideEnd) return 1;
    return (1 - (t - rideEnd) / (settle - 0.1 - rideEnd)).clamp(0.0, 1.0);
  }

  /// Opacité et échelle de la moto (elle s'efface à l'arrivée).
  static double motoOpacity(double t) => t < rideEnd ? 1 : (1 - (t - rideEnd) / 0.35).clamp(0.0, 1.0);
  static double motoScale(double t) => t < rideEnd ? 1 : 1 - 0.4 * ((t - rideEnd) / 0.35).clamp(0.0, 1.0);

  /// Grand point d'arrivée : surgit avec un léger rebond.
  static double endDotScale(double t) {
    final a = rideEnd - 0.04, b = rideEnd + 0.18, c = rideEnd + 0.37;
    if (t < a) return 0;
    if (t < b) return 1.18 * (t - a) / (b - a);
    if (t < c) return 1.18 - 0.18 * (t - b) / (c - b);
    return 1;
  }

  static double _easeInOut(double x) => x < .5 ? 4 * x * x * x : 1 - math.pow(-2 * x + 2, 3).toDouble() / 2;
}
