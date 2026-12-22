import 'package:flutter_test/flutter_test.dart';
import 'package:wami_client/features/bus/data/fake_bus_repository.dart';
import 'package:wami_client/features/community/data/fake_community_repository.dart';
import 'package:wami_client/features/mobility/data/fake_mobility_repository.dart';
import 'package:wami_client/features/mobility/domain/mobility.dart';
import 'package:wami_client/shared/data/fake_catalog.dart';

void main() {
  test('Bus : 3 trajets, 40 places dont certaines prises, place bloquée 10 min', () async {
    final repo = FakeBusRepository(latency: Duration.zero);
    final trips = (await repo.search(from: 'Cotonou', to: 'Parakou', day: DateTime(2026, 12, 23))).valueOrNull!;
    expect(trips, hasLength(3));
    final seats = (await repo.seats(trips.first.id)).valueOrNull!;
    expect(seats, hasLength(40));
    expect(seats.where((s) => !s.free), isNotEmpty);
    final hold = (await repo.hold(trips.first.id, 12)).valueOrNull!;
    expect(hold.expiresAt.difference(DateTime.now()).inMinutes, inInclusiveRange(9, 10));
  });

  test('Bus : même ville au départ et à l’arrivée refusé', () async {
    final r = await FakeBusRepository(latency: Duration.zero).search(from: 'Cotonou', to: 'Cotonou', day: DateTime.now());
    expect(r.isOk, isFalse);
  });

  test('Course : pas de moto pour un groupe, sortie de groupe sans invité refusée', () async {
    final repo = FakeMobilityRepository(latency: Duration.zero);
    final place = Demo.placeById('ganvie');
    final group = (await repo.estimate(place, riders: 3)).valueOrNull!;
    expect(group.any((o) => o.vehicle == Vehicle.moto), isFalse);
    final r = await repo.createGroup(place: place, when: DateTime.now(), meetingPoint: 'Vèdoko', invited: const [], vehicle: Vehicle.car, onePays: false);
    expect(r.isOk, isFalse);
  });

  test('Messages : une demande ne permet pas de répondre avant acceptation', () async {
    final repo = FakeCommunityRepository();
    expect((await repo.send('rodrigue', 'Salut')).isOk, isFalse);
    await repo.accept('rodrigue');
    expect((await repo.send('rodrigue', 'Salut')).isOk, isTrue);
  });
}
