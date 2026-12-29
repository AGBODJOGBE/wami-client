import 'package:equatable/equatable.dart';

import '../../../core/utils/result.dart';
import '../../../shared/domain/entities.dart';

/// Gamme v4 : moto, tricycle, standard, confort, VIP ; minibus au-delà de 4.
enum Vehicle { moto, tricycle, car, comfort, vip, van }

extension VehicleLabel on Vehicle {
  String get label => switch (this) {
        Vehicle.moto => 'Moto',
        Vehicle.tricycle => 'Tricycle',
        Vehicle.car => 'Standard',
        Vehicle.comfort => 'Confort',
        Vehicle.vip => 'VIP',
        Vehicle.van => 'Minibus',
      };
  int get seats => switch (this) { Vehicle.moto => 1, Vehicle.tricycle => 2, Vehicle.car => 4, Vehicle.comfort => 4, Vehicle.vip => 4, Vehicle.van => 8 };

  /// Précision affichée après les places (« clim »).
  String? get extra => switch (this) { Vehicle.comfort => 'clim', Vehicle.vip => 'berline, clim', _ => null };
}

class RideOption extends Equatable {
  const RideOption({required this.vehicle, required this.price, required this.pickupMinutes});
  final Vehicle vehicle;
  final int price;
  final int pickupMinutes;

  @override
  List<Object?> get props => [vehicle, price, pickupMinutes];
}

class Driver extends Equatable {
  const Driver({required this.person, required this.plate, required this.model, required this.rating, required this.trips});
  final Person person;
  final String plate;
  final String model;
  final double rating;
  final int trips;

  @override
  List<Object?> get props => [person, plate];
}

/// Course en cours ou terminée.
class Ride extends Equatable {
  const Ride({required this.id, required this.place, required this.option, required this.driver, this.participants = const []});
  final String id;
  final Place place;
  final RideOption option;
  final Driver driver;

  /// Sortie de groupe : participants (organisateur compris).
  final List<Person> participants;

  bool get isGroup => participants.length > 1;

  @override
  List<Object?> get props => [id];
}

/// Brouillon de course passé d'écran en écran avant la commande.
class RideDraft extends Equatable {
  const RideDraft({required this.place, required this.option, this.participants = const []});
  final Place place;
  final RideOption option;
  final List<Person> participants;

  @override
  List<Object?> get props => [place, option, participants];
}

/// Invitation à une sortie de groupe.
class GroupInvite extends Equatable {
  const GroupInvite({
    required this.id,
    required this.organizer,
    required this.place,
    required this.when,
    required this.meetingPoint,
    required this.going,
    required this.pending,
    required this.estimate,
    required this.vehicle,
  });
  final String id;
  final Person organizer;
  final Place place;
  final DateTime when;
  final String meetingPoint;
  final List<Person> going;
  final List<Person> pending;

  /// Prix total estimé, divisé à l'arrivée entre les présents.
  final int estimate;
  final Vehicle vehicle;

  @override
  List<Object?> get props => [id];
}

/// Routes : `/rides/estimate`, `/rides`, `/rides/{id}`, `/group-rides`,
/// `/outings` (cahier des charges, section 12.2).
abstract interface class MobilityRepository {
  Future<Result<List<RideOption>>> estimate(Place place, {int riders = 1});
  Future<Result<Ride>> request(RideDraft draft);
  Future<Result<void>> cancel(String rideId);
  Future<Result<void>> rate(String rideId, int stars, String? comment);
  Future<Result<void>> scheduleOuting(Place place, DateTime when, RideOption option);
  Future<Result<String>> createGroup({required Place place, required DateTime when, required String meetingPoint, required List<Person> invited, required Vehicle vehicle, required bool onePays});
  Future<Result<GroupInvite>> invite(String id);
  Future<Result<void>> respond(String inviteId, {required bool accept});
}
