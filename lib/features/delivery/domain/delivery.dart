import 'package:equatable/equatable.dart';

import '../../../core/utils/result.dart';
import '../../../core/widgets/scene_image.dart';

class MenuItem extends Equatable {
  const MenuItem({required this.id, required this.name, required this.price, required this.category, this.description = ''});
  final String id;
  final String name;
  final int price;
  final String category;
  final String description;

  @override
  List<Object?> get props => [id];
}

class Restaurant extends Equatable {
  const Restaurant({required this.id, required this.name, required this.scene, required this.cuisine, required this.minutes, required this.fee, required this.menu});
  final String id;
  final String name;
  final Scene scene;
  final String cuisine;
  final int minutes;
  final int fee;
  final List<MenuItem> menu;

  @override
  List<Object?> get props => [id];
}

enum DeliveryStep { accepted, preparing, pickedUp, onTheWay, delivered }

extension DeliveryStepLabel on DeliveryStep {
  String get label => switch (this) {
        DeliveryStep.accepted => 'Commande acceptée',
        DeliveryStep.preparing => 'En préparation',
        DeliveryStep.pickedUp => 'Récupérée par le livreur',
        DeliveryStep.onTheWay => 'En route',
        DeliveryStep.delivered => 'Livrée',
      };
}

class DeliveryOrder extends Equatable {
  const DeliveryOrder({required this.id, required this.title, required this.handoverCode, required this.createdAt});
  final String id;
  final String title;

  /// Code à donner au livreur à la remise (4 chiffres).
  final String handoverCode;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id];
}

/// `/deliveries/estimate`, `/deliveries`, `/businesses/{id}/menu`, `/food-orders`.
abstract interface class DeliveryRepository {
  Future<Result<List<Restaurant>>> restaurants();
  Future<Result<Restaurant>> restaurant(String id);
  Future<Result<int>> estimateParcel({required bool intercity, required String size});
  Future<Result<DeliveryOrder>> order(String id);
}
