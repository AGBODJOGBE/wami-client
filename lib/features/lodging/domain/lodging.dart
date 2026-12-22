import 'package:equatable/equatable.dart';

import '../../../core/utils/result.dart';
import '../../../core/widgets/scene_image.dart';

enum StayKind { hotel, apartment }

class Stay extends Equatable {
  const Stay({
    required this.id,
    required this.name,
    required this.kind,
    required this.scenes,
    required this.area,
    required this.city,
    required this.pricePerNight,
    required this.rating,
    required this.amenities,
    required this.description,
    this.stationRide = 1500,
  });
  final String id;
  final String name;
  final StayKind kind;
  final List<Scene> scenes;
  final String area;
  final String city;

  /// Hôtel : prix par nuit. Appartement : loyer mensuel.
  final int pricePerNight;
  final double rating;
  final List<String> amenities;
  final String description;

  /// Course depuis la gare routière, proposée avec la réservation.
  final int stationRide;

  @override
  List<Object?> get props => [id];
}

/// `/stays/search`, `/stays/{id}`, `/bookings`, `/visit-requests`.
abstract interface class LodgingRepository {
  Future<Result<List<Stay>>> search({required String city, required StayKind kind});
  Future<Result<Stay>> stay(String id);
}
