import '../../../core/error/failures.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/scene_image.dart';
import '../domain/lodging.dart';

/// Établissements FICTIFS de démonstration.
class FakeLodgingRepository implements LodgingRepository {
  static const _stays = [
    Stay(id: 'h1', name: 'Hôtel Les Cocotiers', kind: StayKind.hotel, scenes: [Scene.room, Scene.room2], area: 'Haie Vive', city: 'Cotonou', pricePerNight: 18000, rating: 4.6,
        amenities: ['Wi-Fi', 'Clim', 'Petit-déjeuner', 'Parking'], description: 'Chambres calmes à deux pas des maquis de Haie Vive.'),
    Stay(id: 'h2', name: 'Résidence Lagune', kind: StayKind.hotel, scenes: [Scene.room3, Scene.room], area: 'Akpakpa', city: 'Cotonou', pricePerNight: 25000, rating: 4.4,
        amenities: ['Wi-Fi', 'Clim', 'Piscine'], description: 'Vue sur la lagune, piscine et terrasse.'),
    Stay(id: 'a1', name: 'Appartement 2 pièces meublé', kind: StayKind.apartment, scenes: [Scene.room2, Scene.room3], area: 'Fidjrossè', city: 'Cotonou', pricePerNight: 150000, rating: 4.7,
        amenities: ['Meublé', 'Clim', 'Gardien', 'Groupe électrogène'], description: 'Loyer mensuel. Proche de la plage, quartier calme.'),
  ];

  @override
  Future<Result<List<Stay>>> search({required String city, required StayKind kind}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return Ok(_stays.where((s) => s.kind == kind && s.city == city).toList());
  }

  @override
  Future<Result<Stay>> stay(String id) async {
    final s = _stays.where((x) => x.id == id).firstOrNull;
    return s == null ? const Err(UnavailableFailure('Logement introuvable.')) : Ok(s);
  }
}
