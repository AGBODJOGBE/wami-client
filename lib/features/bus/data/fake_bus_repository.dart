import '../../../core/error/failures.dart';
import '../../../core/utils/result.dart';
import '../domain/bus.dart';

/// Compagnies et horaires FICTIFS (« Compagnie A, B, C ») : les vraies
/// données viendront de Bus Bénin. Aucun nom de compagnie réelle n'est utilisé.
class FakeBusRepository implements BusRepository {
  FakeBusRepository({this.latency = const Duration(milliseconds: 500)});
  final Duration latency;
  final Map<String, BusTrip> _trips = {};
  final Map<String, BusHold> _holds = {};
  final DateTime _started = DateTime.now();

  @override
  List<String> cities() => const ['Cotonou', 'Porto-Novo', 'Bohicon', 'Parakou', 'Natitingou', 'Djougou', 'Lomé', 'Lagos', 'Niamey'];

  @override
  Future<Result<List<BusTrip>>> search({required String from, required String to, required DateTime day}) async {
    await Future<void>.delayed(latency);
    if (from == to) return const Err(ValidationFailure('Choisis deux villes différentes.'));
    final base = DateTime(day.year, day.month, day.day);
    final hours = from == 'Cotonou' && to == 'Parakou' ? 8 : 4;
    final price = hours * 1000 + 1000;
    final list = [
      BusTrip(id: '$from-$to-1', company: 'Compagnie A', from: from, to: to, depart: base.add(const Duration(hours: 6)), arrive: base.add(Duration(hours: 6 + hours)), price: price, seatsLeft: 12, station: 'Gare de Jonquet', amenities: const ['Clim', 'Bagage 20 kg']),
      BusTrip(id: '$from-$to-2', company: 'Compagnie B', from: from, to: to, depart: base.add(const Duration(hours: 7, minutes: 30)), arrive: base.add(Duration(hours: 7 + hours, minutes: 45)), price: price - 500, seatsLeft: 4, station: 'Gare de Dantokpa', amenities: const ['Bagage 15 kg']),
      BusTrip(id: '$from-$to-3', company: 'Compagnie C', from: from, to: to, depart: base.add(const Duration(hours: 13)), arrive: base.add(Duration(hours: 13 + hours, minutes: 30)), price: price + 500, seatsLeft: 23, station: 'Gare de Jonquet', amenities: const ['Clim', 'Wi-Fi', 'Prises']),
    ];
    for (final t in list) {
      _trips[t.id] = t;
    }
    return Ok(list);
  }

  @override
  BusTrip? trip(String tripId) => _trips[tripId];

  @override
  Future<Result<List<BusSeat>>> seats(String tripId) async {
    await Future<void>.delayed(latency);
    const taken = {1, 2, 5, 6, 9, 14, 15, 21, 22, 27, 30};
    return Ok([for (var n = 1; n <= 40; n++) BusSeat(n, free: !taken.contains(n))]);
  }

  @override
  Future<Result<BusHold>> hold(String tripId, int seat) async {
    await Future<void>.delayed(latency);
    final trip = _trips[tripId];
    if (trip == null) return const Err(UnavailableFailure('Ce trajet n’est plus disponible.'));
    final h = BusHold(id: 'hold-$tripId-$seat', trip: trip, seat: seat, expiresAt: DateTime.now().add(const Duration(minutes: 10)));
    _holds[h.id] = h;
    return Ok(h);
  }

  @override
  Future<Result<BusTicket>> ticket(String id) async {
    await Future<void>.delayed(latency);
    final h = _holds[id] ?? _holds.values.lastOrNull;
    if (h == null) return const Err(UnavailableFailure('Billet introuvable.'));
    return Ok(BusTicket(id: id, trip: h.trip, seat: h.seat, passenger: 'Afi Dossou', code: 'BB-${h.seat.toString().padLeft(2, '0')}-7Q4K'));
  }

  @override
  Future<Result<BusLive>> live(String tripId) async {
    final elapsed = DateTime.now().difference(_started).inSeconds;
    final p = ((elapsed % 60) / 60).toDouble();
    final stop = p < .3 ? 'Abomey-Calavi' : (p < .6 ? 'Bohicon' : (p < .85 ? 'Dassa-Zoumè' : 'Parakou'));
    return Ok(BusLive(progress: p, nextStop: stop, delayMinutes: 10));
  }
}
