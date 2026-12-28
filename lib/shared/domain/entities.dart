import 'dart:ui' show Color;

import 'package:equatable/equatable.dart';

import '../../core/widgets/scene_image.dart';

/// Personne (auteur, ami, chauffeur…), vue courte.
class Person extends Equatable {
  const Person({required this.id, required this.name, required this.initials, required this.color, this.handle, this.verified = false});
  final String id;
  final String name;
  final String initials;
  final Color color;
  final String? handle;
  final bool verified;

  @override
  List<Object?> get props => [id];
}

enum PlaceKind { beach, maquis, restaurant, market, culture, nature, nightlife, lodging }

extension PlaceKindLabel on PlaceKind {
  String get label => switch (this) {
        PlaceKind.beach => 'Plage',
        PlaceKind.maquis => 'Maquis',
        PlaceKind.restaurant => 'Restaurant',
        PlaceKind.market => 'Marché',
        PlaceKind.culture => 'Culture',
        PlaceKind.nature => 'Nature',
        PlaceKind.nightlife => 'Soirée',
        PlaceKind.lodging => 'Hébergement',
      };
}

/// Affluence : 0 calme → 1 bondé.
enum Crowd { calm, lively, busy }

extension CrowdLabel on Crowd {
  String get label => switch (this) { Crowd.calm => 'Calme', Crowd.lively => 'Animé', Crowd.busy => 'Bondé' };
}

class Place extends Equatable {
  const Place({
    required this.id,
    required this.name,
    required this.kind,
    required this.scene,
    required this.area,
    required this.minutes,
    required this.rideFrom,
    required this.lat,
    required this.lng,
    required this.description,
    required this.crowdByHour,
    this.entry,
    this.hours,
    this.businessId,
    this.visitedBy = 0,
  });

  final String id;
  final String name;
  final PlaceKind kind;
  final Scene scene;

  /// Quartier ou ville (« Cotonou, Fidjrossè »).
  final String area;

  /// Trajet estimé depuis la position de l'utilisateur.
  final int minutes;

  /// Prix de course estimé (moto), en F CFA.
  final int rideFrom;
  final double lat;
  final double lng;
  final String description;

  /// Affluence de 16 h à 24 h (9 valeurs de 0 à 1).
  final List<double> crowdByHour;

  /// « Accès libre », « 2 000 F »…
  final String? entry;
  final String? hours;

  /// Établissement partenaire (menu, réservations).
  final String? businessId;
  final int visitedBy;

  Crowd crowdAt(int hour) {
    final v = _crowdValue(hour);
    return v < .35 ? Crowd.calm : (v < .7 ? Crowd.lively : Crowd.busy);
  }

  /// Affluence en barres (1 à 4) pour l'heure donnée.
  int crowdLevelAt(int hour) => (_crowdValue(hour) * 4).ceil().clamp(1, 4);

  double _crowdValue(int hour) {
    final last = crowdByHour.length - 1;
    final i = hour < 16 ? 0 : (hour - 16 > last ? last : hour - 16);
    return crowdByHour[i];
  }

  /// Établissement partenaire qui livre (maquis, restaurant). RG-67.
  bool get delivers => businessId != null && (kind == PlaceKind.maquis || kind == PlaceKind.restaurant);

  /// Hébergement partenaire réservable. RG-67.
  bool get bookable => businessId != null && kind == PlaceKind.lodging;

  @override
  List<Object?> get props => [id];
}

class TicketType extends Equatable {
  const TicketType({required this.id, required this.name, required this.price, required this.left});
  final String id;
  final String name;
  final int price;
  final int left;

  @override
  List<Object?> get props => [id];
}

class WamiEvent extends Equatable {
  const WamiEvent({
    required this.id,
    required this.name,
    required this.kind,
    required this.scene,
    required this.start,
    required this.end,
    required this.placeId,
    required this.venue,
    required this.organizer,
    required this.description,
    required this.tickets,
    required this.going,
  });
  final String id;
  final String name;
  final String kind;
  final Scene scene;
  final DateTime start;
  final DateTime end;
  final String placeId;
  final String venue;
  final String organizer;
  final String description;
  final List<TicketType> tickets;
  final int going;

  @override
  List<Object?> get props => [id];
}

class Comment extends Equatable {
  const Comment({required this.author, required this.text, required this.when});
  final Person author;
  final String text;
  final String when;

  @override
  List<Object?> get props => [author, text, when];
}

class Post extends Equatable {
  const Post({
    required this.id,
    required this.author,
    required this.placeId,
    required this.scene,
    required this.caption,
    required this.when,
    required this.likes,
    this.liked = false,
    this.comments = const [],
    this.followedBy,
  });

  final String id;
  final Person author;
  final String placeId;
  final Scene scene;
  final String caption;

  /// « Y était dimanche »
  final String when;
  final int likes;
  final bool liked;
  final List<Comment> comments;

  /// Preuve sociale (« suivi par Kevin »).
  final String? followedBy;

  Post copyWith({int? likes, bool? liked, List<Comment>? comments}) => Post(
        id: id,
        author: author,
        placeId: placeId,
        scene: scene,
        caption: caption,
        when: when,
        likes: likes ?? this.likes,
        liked: liked ?? this.liked,
        comments: comments ?? this.comments,
        followedBy: followedBy,
      );

  @override
  List<Object?> get props => [id, likes, liked, comments];
}

/// Rond de la rangée « Ce soir ».
class Story extends Equatable {
  const Story({required this.id, required this.label, required this.scene, required this.postIds, this.seen = false});
  final String id;
  final String label;
  final Scene scene;
  final List<String> postIds;
  final bool seen;

  @override
  List<Object?> get props => [id, seen];
}

/// Actions d'un lieu (RG-67) : seules celles qui existent pour ce lieu
/// s'affichent, dans cet ordre.
enum PlaceAction { go, delivery, ticket, book, group }

List<PlaceAction> placeActions(Place place, {required bool eventOnSale}) => [
      PlaceAction.go,
      if (place.delivers) PlaceAction.delivery,
      if (eventOnSale) PlaceAction.ticket,
      if (place.bookable) PlaceAction.book,
      PlaceAction.group,
    ];
