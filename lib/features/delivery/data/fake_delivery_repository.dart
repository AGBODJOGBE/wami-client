import '../../../core/error/failures.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/scene_image.dart';
import '../domain/delivery.dart';

class FakeDeliveryRepository implements DeliveryRepository {
  static const _restaurants = [
    Restaurant(
      id: 'saveurs', name: 'Saveurs du Littoral', scene: Scene.maquis, cuisine: 'Poisson braisé, attiéké', minutes: 30, fee: 600,
      menu: [
        MenuItem(id: 'poulet', name: 'Poulet braisé', price: 3500, category: 'Grillades', description: 'Demi-poulet, alloco'),
        MenuItem(id: 'carpe', name: 'Carpe braisée', price: 4500, category: 'Grillades', description: 'Carpe entière, attiéké'),
        MenuItem(id: 'amiwo', name: 'Amiwo au poulet', price: 2500, category: 'Plats', description: 'Pâte rouge, sauce tomate'),
        MenuItem(id: 'atassi', name: 'Atassi', price: 1500, category: 'Plats', description: 'Riz et haricots'),
        MenuItem(id: 'bissap', name: 'Bissap', price: 500, category: 'Boissons'),
        MenuItem(id: 'sodabi', name: 'Jus de baobab', price: 700, category: 'Boissons'),
      ],
    ),
    Restaurant(
      id: 'chez-maman', name: 'Chez Maman Afi', scene: Scene.market, cuisine: 'Cuisine béninoise', minutes: 25, fee: 500,
      menu: [
        MenuItem(id: 'pate', name: 'Pâte noire, sauce gombo', price: 1500, category: 'Plats'),
        MenuItem(id: 'telibo', name: 'Télibo, sauce feuilles', price: 1500, category: 'Plats'),
        MenuItem(id: 'eau', name: 'Eau 1,5 L', price: 500, category: 'Boissons'),
      ],
    ),
  ];

  @override
  Future<Result<List<Restaurant>>> restaurants() async => const Ok(_restaurants);

  @override
  Future<Result<Restaurant>> restaurant(String id) async {
    final r = _restaurants.where((x) => x.id == id).firstOrNull;
    return r == null ? const Err(UnavailableFailure('Établissement introuvable.')) : Ok(r);
  }

  @override
  Future<Result<int>> estimateParcel({required bool intercity, required String size}) async {
    final base = intercity ? 2500 : 900;
    final factor = switch (size) { 'Moyen' => 1.4, 'Grand' => 2.0, _ => 1.0 };
    return Ok(((base * factor) / 50).round() * 50);
  }

  @override
  Future<Result<DeliveryOrder>> order(String id) async => Ok(DeliveryOrder(id: id, title: 'Commande $id', handoverCode: '4821', createdAt: DateTime.now()));
}
