import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/features/discover/presentation/widgets/sky_header.dart';

void main() {
  group('Ciel du Fil', () {
    SkyPhase at(int h, [int m = 0]) => skyPhaseAt(DateTime(2026, 12, 29, h, m));

    test('le jour de 6 h 30 à 17 h', () {
      expect(at(6, 30), SkyPhase.day);
      expect(at(12), SkyPhase.day);
      expect(at(16, 59), SkyPhase.day);
    });

    test('le coucher de soleil de 17 h à 19 h', () {
      expect(at(17), SkyPhase.evening);
      expect(at(18, 45), SkyPhase.evening);
    });

    test('la nuit de 19 h à 6 h 30', () {
      expect(at(19), SkyPhase.night);
      expect(at(0), SkyPhase.night);
      expect(at(6, 29), SkyPhase.night);
    });
  });
}
