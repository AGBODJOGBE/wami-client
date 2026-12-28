import '../../../core/utils/result.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../../mobility/domain/mobility.dart';
import '../domain/activity.dart';

/// Activités de démonstration, cohérentes avec le prototype v4 (10.1).
class FakeActivityRepository implements ActivityRepository {
  FakeActivityRepository({this.latency = const Duration(milliseconds: 300)});
  final Duration latency;

  static const _driver = Driver(person: Demo.romuald, plate: 'AB 4521 RB', model: 'Moto TVS orange WAMI', rating: 4.9, trips: 1284);

  @override
  Future<Result<List<Activity>>> activities() async {
    await Future<void>.delayed(latency);
    final haieVive = Demo.placeById('amazone');
    final event = Demo.events.first;
    return Ok([
      Activity(
        id: 'W-24817',
        kind: ActivityKind.ride,
        status: ActivityStatus.ongoing,
        reference: 'Course W-24817',
        subtitle: 'Moto · ${_driver.person.name}',
        from: ('Départ', 'Vèdoko'),
        to: ('Arrivée', haieVive.area),
        step: 2,
        eta: '4 min',
        route: '/course',
        extra: Ride(id: 'W-24817', place: haieVive, option: RideOption(vehicle: Vehicle.moto, price: haieVive.rideFrom, pickupMinutes: 4), driver: _driver),
      ),
      const Activity(
        id: 'C-3391',
        kind: ActivityKind.meal,
        status: ActivityStatus.ongoing,
        reference: 'Commande C-3391',
        subtitle: 'Chez Maman Afi · 2 articles',
        from: ('Restaurant', 'Cadjèhoun'),
        to: ('Livrer à', 'Fidjrossè'),
        step: 1,
        eta: '25 min',
        route: '/livraison/suivi/C-3391',
      ),
      const Activity(
        id: 'BB-77120',
        kind: ActivityKind.bus,
        status: ActivityStatus.upcoming,
        reference: 'Billet BB-77120',
        subtitle: 'Bus · sam. 3 janv. · 6 h 30 · place 14',
        from: ('De', 'Cotonou, Jonquet'),
        to: ('À', 'Parakou'),
        step: 0,
        route: '/bus',
      ),
      Activity(
        id: 'pass-${event.id}',
        kind: ActivityKind.event,
        status: ActivityStatus.upcoming,
        reference: event.name,
        subtitle: '2 pass · ${event.kind}',
        from: ('Lieu', event.venue),
        to: ('Entrée', 'QR dans le billet'),
        step: 0,
        route: '/billet/${event.id}',
      ),
      const Activity(
        id: 'g2',
        kind: ActivityKind.group,
        status: ActivityStatus.upcoming,
        reference: 'Sortie à Ganvié',
        subtitle: 'Avec Kevin et Sena · sam. 8 h 30',
        from: ('Rendez-vous', 'Carrefour Vèdoko'),
        to: ('Ta part', '≈ 1 300 F'),
        step: 0,
        route: '/rendez-vous/g2',
      ),
      const Activity(
        id: 'R-1182',
        kind: ActivityKind.stay,
        status: ActivityStatus.upcoming,
        reference: 'Réservation R-1182',
        subtitle: 'Villa · 12 – 14 janv. · 2 voyageurs',
        from: ('Arrivée', '12 janv. dès 14 h'),
        to: ('Départ', '14 janv. avant 11 h'),
        step: 0,
        route: '/reservation/h1?nuits=2',
      ),
      const Activity(
        id: 'K-5530',
        kind: ActivityKind.parcel,
        status: ActivityStatus.done,
        reference: 'Colis K-5530',
        subtitle: 'Livré à Akpakpa · 24 déc.',
        from: ('De', 'Fidjrossè'),
        to: ('À', 'Akpakpa'),
        route: '/livraison/suivi/K-5530',
      ),
      const Activity(
        id: 'g1',
        kind: ActivityKind.group,
        status: ActivityStatus.done,
        reference: 'Sortie de groupe',
        subtitle: 'Ganvié · 4 participants',
        from: ('Rendez-vous', 'Carrefour Vèdoko'),
        to: ('Ta part', '1 300 F'),
        route: '/invitation/g1',
      ),
    ]);
  }
}
