import 'dart:ui' show Color;

import '../../../core/error/failures.dart';
import '../../../core/utils/result.dart';
import '../../../shared/data/fake_catalog.dart';
import '../../../shared/domain/entities.dart';
import '../domain/mobility.dart';

/// Courses simulées. Tarif de démonstration : prise en charge + distance
/// (la grille réelle se règle dans le back-office, module Tarifs).
class FakeMobilityRepository implements MobilityRepository {
  FakeMobilityRepository({this.latency = const Duration(milliseconds: 500)});
  final Duration latency;

  static const romuald = Driver(
    person: Demo.romuald,
    plate: 'AB 4521 RB',
    model: 'Moto TVS orange WAMI',
    rating: 4.9,
    trips: 1284,
  );

  @override
  Future<Result<List<RideOption>>> estimate(Place place, {int riders = 1}) async {
    await Future<void>.delayed(latency);
    final base = place.rideFrom;
    int round(double v) => (v / 50).round() * 50;
    return Ok([
      if (riders <= 1) RideOption(vehicle: Vehicle.moto, price: base, pickupMinutes: 4),
      if (riders <= 2) RideOption(vehicle: Vehicle.tricycle, price: round(base * 1.5), pickupMinutes: 8),
      if (riders <= 4) RideOption(vehicle: Vehicle.car, price: round(base * 2.6), pickupMinutes: 5),
      if (riders <= 4) RideOption(vehicle: Vehicle.comfort, price: round(base * 3.7), pickupMinutes: 7),
      if (riders <= 4) RideOption(vehicle: Vehicle.vip, price: round(base * 5.8), pickupMinutes: 10),
      if (riders > 4) RideOption(vehicle: Vehicle.van, price: round(base * 4.5), pickupMinutes: 12),
    ]);
  }

  @override
  Future<Result<Ride>> request(RideDraft draft) async {
    await Future<void>.delayed(latency * 6);
    final driver = draft.option.vehicle == Vehicle.moto
        ? romuald
        : const Driver(person: Person(id: 'eric', name: 'Éric H.', initials: 'EH', color: Color(0xFFB8E0FF)), plate: 'BC 1187 RB', model: 'Toyota Corolla grise', rating: 4.8, trips: 642);
    return Ok(Ride(id: 'ride-${DateTime.now().millisecondsSinceEpoch}', place: draft.place, option: draft.option, driver: driver, participants: draft.participants));
  }

  @override
  Future<Result<void>> cancel(String rideId) async => const Ok(null);

  @override
  Future<Result<void>> rate(String rideId, int stars, String? comment) async {
    if (stars < 1 || stars > 5) return const Err(ValidationFailure('Choisissez une note.'));
    return const Ok(null);
  }

  @override
  Future<Result<void>> scheduleOuting(Place place, DateTime when, RideOption option) async {
    await Future<void>.delayed(latency);
    if (when.isBefore(DateTime.now().add(const Duration(minutes: 30)))) {
      return const Err(ValidationFailure('Programmez au moins 30 minutes à l’avance.'));
    }
    return const Ok(null);
  }

  @override
  Future<Result<String>> createGroup({required Place place, required DateTime when, required String meetingPoint, required List<Person> invited, required Vehicle vehicle, required bool onePays}) async {
    await Future<void>.delayed(latency);
    if (invited.isEmpty) return const Err(ValidationFailure('Invitez au moins une personne.'));
    if (meetingPoint.trim().isEmpty) return const Err(ValidationFailure('Indiquez un point de rencontre public.'));
    return const Ok('g1');
  }

  @override
  Future<Result<GroupInvite>> invite(String id) async {
    await Future<void>.delayed(latency);
    final now = DateTime.now();
    final saturday = DateTime(now.year, now.month, now.day + ((DateTime.saturday - now.weekday) % 7 == 0 ? 7 : (DateTime.saturday - now.weekday) % 7), 8, 30);
    return Ok(GroupInvite(
      id: id,
      organizer: Demo.kevin,
      place: Demo.placeById('ganvie'),
      when: saturday,
      meetingPoint: 'Carrefour Vèdoko, devant la pharmacie',
      going: const [Demo.kevin, Demo.sena],
      pending: const [Demo.me, Demo.joel],
      estimate: 3900,
      vehicle: Vehicle.car,
    ));
  }

  @override
  Future<Result<void>> respond(String inviteId, {required bool accept}) async {
    await Future<void>.delayed(latency);
    return const Ok(null);
  }
}
