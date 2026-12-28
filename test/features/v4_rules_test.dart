import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/features/activities/data/fake_activity_repository.dart';
import 'package:wami_client/features/activities/domain/activity.dart';
import 'package:wami_client/features/activities/presentation/activities_cubit.dart';
import 'package:wami_client/shared/data/fake_catalog.dart';
import 'package:wami_client/shared/domain/entities.dart';

void main() {
  group('RG-67 : actions d’un lieu', () {
    test('un maquis qui livre propose Y aller, Se faire livrer, À plusieurs', () {
      expect(placeActions(Demo.placeById('saveurs'), eventOnSale: false), [PlaceAction.go, PlaceAction.delivery, PlaceAction.group]);
    });

    test('une plage sans établissement ne propose ni livraison ni réservation', () {
      expect(placeActions(Demo.placeById('fidjrosse'), eventOnSale: false), [PlaceAction.go, PlaceAction.group]);
    });

    test('un événement en vente ajoute Billet avant À plusieurs', () {
      expect(placeActions(Demo.placeById('amazone'), eventOnSale: true), [PlaceAction.go, PlaceAction.ticket, PlaceAction.group]);
    });
  });

  group('RG-71 : Mes activités', () {
    test('en cours d’abord, puis à venir, puis terminées', () async {
      final list = (await FakeActivityRepository(latency: Duration.zero).activities()).valueOrNull!;
      final order = list.map((a) => a.status.index).toList();
      expect(order, [...order]..sort());
    });

    test('filtre et recherche', () async {
      final cubit = ActivitiesCubit(FakeActivityRepository(latency: Duration.zero));
      await cubit.load();
      final all = cubit.state.all.length;
      cubit.setFilter(ActivityStatus.ongoing);
      expect(cubit.state.visible.every((a) => a.status == ActivityStatus.ongoing), isTrue);
      expect(cubit.state.count(null), all);
      cubit.setFilter(null);
      cubit.search('parakou');
      expect(cubit.state.visible.single.kind, ActivityKind.bus);
      await cubit.close();
    });
  });
}
