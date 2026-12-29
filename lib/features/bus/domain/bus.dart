import 'package:equatable/equatable.dart';

import '../../../core/utils/result.dart';

class BusTrip extends Equatable {
  const BusTrip({
    required this.id,
    required this.company,
    required this.from,
    required this.to,
    required this.depart,
    required this.arrive,
    required this.price,
    required this.seatsLeft,
    required this.station,
    this.amenities = const [],
  });
  final String id;
  final String company;
  final String from;
  final String to;
  final DateTime depart;
  final DateTime arrive;
  final int price;
  final int seatsLeft;

  /// Gare de départ (pour la course jusqu'à la gare).
  final String station;
  final List<String> amenities;

  Duration get duration => arrive.difference(depart);

  @override
  List<Object?> get props => [id];
}

class BusSeat extends Equatable {
  const BusSeat(this.number, {this.free = true});
  final int number;
  final bool free;

  @override
  List<Object?> get props => [number, free];
}

/// Place bloquée 10 minutes pendant le paiement.
class BusHold extends Equatable {
  const BusHold({required this.id, required this.trip, required this.seat, required this.expiresAt});
  final String id;
  final BusTrip trip;
  final int seat;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [id];
}

class BusTicket extends Equatable {
  const BusTicket({required this.id, required this.trip, required this.seat, required this.passenger, required this.code});
  final String id;
  final BusTrip trip;
  final int seat;
  final String passenger;
  final String code;

  @override
  List<Object?> get props => [id];
}

/// Position du bus en direct.
class BusLive extends Equatable {
  const BusLive({required this.progress, required this.nextStop, required this.delayMinutes});
  final double progress;
  final String nextStop;
  final int delayMinutes;

  @override
  List<Object?> get props => [progress, nextStop, delayMinutes];
}

/// Intégration Bus Bénin (SaaS des compagnies), via l'API WAMI :
/// `/bus/stops`, `/bus/trips`, `/bus/trips/{id}/seats`, `/bus/holds`,
/// `/bus/holds/{id}/pay`, `/bus/tickets`, `/bus/trips/{id}/live` (section 9).
abstract interface class BusRepository {
  List<String> cities();
  Future<Result<List<BusTrip>>> search({required String from, required String to, required DateTime day});
  /// Un trajet déjà trouvé par [search] (null s'il n'est plus proposé).
  BusTrip? trip(String tripId);
  Future<Result<List<BusSeat>>> seats(String tripId);
  Future<Result<BusHold>> hold(String tripId, int seat);
  Future<Result<BusTicket>> ticket(String id);
  Future<Result<BusLive>> live(String tripId);
}
