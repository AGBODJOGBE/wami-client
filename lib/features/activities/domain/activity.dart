import 'package:equatable/equatable.dart';

import '../../../core/utils/result.dart';

/// Ce que l'utilisateur a commandé ou réservé, tous services confondus.
enum ActivityKind { ride, meal, parcel, bus, stay, group, event }

enum ActivityStatus {
  ongoing('En cours'),
  upcoming('À venir'),
  done('Terminée');

  const ActivityStatus(this.label);
  final String label;
}

/// Une ligne de « Mes activités » (RG-71) : course, commande, colis, billet,
/// réservation ou sortie de groupe, avec son étape et ses deux repères.
class Activity extends Equatable {
  const Activity({
    required this.id,
    required this.kind,
    required this.status,
    required this.reference,
    required this.subtitle,
    required this.from,
    required this.to,
    required this.route,
    this.step,
    this.eta,
    this.extra,
  });

  final String id;
  final ActivityKind kind;
  final ActivityStatus status;

  /// « Course W-24817 », « Billet BB-77120 ».
  final String reference;
  final String subtitle;

  /// Deux repères affichés côte à côte : (libellé, valeur).
  final (String, String) from;
  final (String, String) to;

  /// Étape courante sur 4 (0 = pas commencé) ; null pour une activité terminée.
  final int? step;

  /// « 4 min », « 25 min ».
  final String? eta;

  /// Écran de suivi ou de détail, et l'objet qu'il attend s'il en faut un.
  final String route;
  final Object? extra;

  static const steps = 4;

  @override
  List<Object?> get props => [id, status, step, eta];
}

abstract interface class ActivityRepository {
  /// Activités des 12 derniers mois, en cours d'abord, puis à venir, puis terminées.
  Future<Result<List<Activity>>> activities();
}
