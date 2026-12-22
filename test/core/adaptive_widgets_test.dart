import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/core/adaptive/buttons.dart';
import 'package:wami_client/core/adaptive/dialogs.dart';
import 'package:wami_client/core/adaptive/glass.dart';
import 'package:wami_client/core/adaptive/segmented.dart';

import '../helpers/pump.dart';

void main() {
  for (final p in platforms) {
    final ios = p == TargetPlatform.iOS;

    testWidgets('Bouton principal — ${name(p)}', (tester) async {
      var taps = 0;
      await pumpOn(tester, WamiButton(label: 'Recevoir le code', onPressed: () => taps++), platform: p);
      expect(find.byType(CupertinoButton), ios ? findsOneWidget : findsNothing);
      expect(find.byType(FilledButton), ios ? findsNothing : findsOneWidget);
      await tester.tap(find.text('Recevoir le code'));
      expect(taps, 1);
    });

    testWidgets('Bouton désactivé — ${name(p)}', (tester) async {
      await pumpOn(tester, const WamiButton(label: 'Continuer', onPressed: null), platform: p);
      await tester.tap(find.text('Continuer'));
      // Aucun plantage, aucun effet : rien à compter.
      expect(find.text('Continuer'), findsOneWidget);
    });

    testWidgets('Segments — ${name(p)}', (tester) async {
      var v = 'a';
      await pumpOn(
        tester,
        StatefulBuilder(builder: (context, set) => WamiSegmented<String>(values: const ['a', 'b'], labels: const ['Pour vous', 'Abonnements'], selected: v, onChanged: (x) => set(() => v = x))),
        platform: p,
      );
      expect(find.byType(CupertinoSlidingSegmentedControl<String>), ios ? findsOneWidget : findsNothing);
      expect(find.byType(SegmentedButton<String>), ios ? findsNothing : findsOneWidget);
      await tester.tap(find.text('Abonnements'));
      await tester.pumpAndSettle();
      expect(v, 'b');
    });

    testWidgets('Alerte — ${name(p)}', (tester) async {
      bool? answer;
      await pumpOn(
        tester,
        Builder(builder: (context) => TextButton(
          onPressed: () async => answer = await showWamiAlert<bool>(context, title: 'Annuler la course ?', actions: const [
            WamiDialogAction(label: 'Garder', value: false),
            WamiDialogAction(label: 'Annuler la course', value: true, isDestructive: true),
          ]),
          child: const Text('ouvrir'),
        )),
        platform: p,
      );
      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoAlertDialog), ios ? findsOneWidget : findsNothing);
      expect(find.byType(AlertDialog), ios ? findsNothing : findsOneWidget);
      await tester.tap(find.text('Annuler la course'));
      await tester.pumpAndSettle();
      expect(answer, isTrue);
    });

    testWidgets('Menu d’actions — ${name(p)}', (tester) async {
      await pumpOn(
        tester,
        Builder(builder: (context) => TextButton(
          onPressed: () => showWamiActionSheet<String>(context, title: 'Votre ville', actions: const [WamiDialogAction(label: 'Cotonou', value: 'cotonou')]),
          child: const Text('ouvrir'),
        )),
        platform: p,
      );
      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoActionSheet), ios ? findsOneWidget : findsNothing);
      expect(find.text('Cotonou'), findsOneWidget);
    });

    testWidgets('Verre flouté sur iPhone seulement — ${name(p)}', (tester) async {
      await pumpOn(tester, const WamiGlass(child: SizedBox(width: 40, height: 40)), platform: p);
      expect(find.byType(BackdropFilter), ios ? findsOneWidget : findsNothing);
    });
  }
}
