import 'dart:ui' show Color;

import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../core/widgets/scene_image.dart';
import '../domain/catalog_repository.dart';
import '../domain/entities.dart';

/// Données de démonstration (serveur simulé).
///
/// Les lieux et événements sont réels ; les PRIX des pass d'événements sont
/// fictifs tant que les organisateurs n'ont pas confirmé les leurs (à valider).
abstract final class Demo {
  static const me = Person(id: 'me', name: 'Afi Dossou', initials: 'AD', color: Color(0xFFFF7A2E), handle: 'afi.dossou', verified: true);
  static const kevin = Person(id: 'kevin', name: 'Kevin D.', initials: 'KD', color: Color(0xFFFFD27A), handle: 'kevin.d');
  static const joel = Person(id: 'joel', name: 'Joël M.', initials: 'JM', color: Color(0xFFC9B8FF), handle: 'joel.m', verified: true);
  static const aicha = Person(id: 'aicha', name: 'Aïcha K.', initials: 'AK', color: Color(0xFFFFB27A), handle: 'aicha.k');
  static const sena = Person(id: 'sena', name: 'Sena B.', initials: 'SB', color: Color(0xFFB8E0FF), handle: 'sena.b');
  static const rodrigue = Person(id: 'rodrigue', name: 'Rodrigue O.', initials: 'RO', color: Color(0xFFC8E6A0), handle: 'rodrigue.o');
  static const romuald = Person(id: 'romuald', name: 'Romuald A.', initials: 'RA', color: Color(0xFF9FD8CF));
  static const people = [me, kevin, joel, aicha, sena, rodrigue];

  static const places = [
    Place(
      id: 'fidjrosse', name: 'Plage de Fidjrossè', kind: PlaceKind.beach, scene: Scene.beach, area: 'Cotonou, Fidjrossè',
      minutes: 14, rideFrom: 800, lat: 6.3536, lng: 2.3601, entry: 'Accès libre', hours: 'Toute la journée',
      description: 'La plage des Cotonois le soir : brochettes, musique et coucher de soleil sur l’océan.',
      crowdByHour: [.4, .55, .8, .9, .75, .6, .45, .3, .2], visitedBy: 1248,
    ),
    Place(
      id: 'ganvie', name: 'Ganvié', kind: PlaceKind.culture, scene: Scene.lagoon, area: 'Sô-Ava, lac Nokoué',
      minutes: 25, rideFrom: 1500, lat: 6.4667, lng: 2.4167, entry: 'Pirogue dès 3 000 F', hours: '7 h – 18 h',
      description: 'La cité lacustre sur pilotis, à visiter en pirogue depuis l’embarcadère d’Abomey-Calavi.',
      crowdByHour: [.5, .4, .3, .1, .05, .05, .05, .05, .05], visitedBy: 312,
    ),
    Place(
      id: 'dantokpa', name: 'Marché Dantokpa', kind: PlaceKind.market, scene: Scene.market, area: 'Cotonou, Missèbo',
      minutes: 9, rideFrom: 500, lat: 6.3732, lng: 2.4339, entry: 'Accès libre', hours: '6 h – 19 h',
      description: 'Le plus grand marché à ciel ouvert d’Afrique de l’Ouest. Pagnes, épices, artisanat.',
      crowdByHour: [.9, .8, .6, .3, .1, .05, .05, .05, .05], visitedBy: 856,
    ),
    Place(
      id: 'saveurs', name: 'Saveurs du Littoral', kind: PlaceKind.maquis, scene: Scene.maquis, area: 'Cotonou, Haie Vive',
      minutes: 7, rideFrom: 500, lat: 6.3654, lng: 2.4012, entry: 'Plats dès 2 500 F', hours: '11 h – 23 h', businessId: 'saveurs',
      description: 'Maquis de poisson braisé et d’attiéké, terrasse animée le week-end.',
      crowdByHour: [.2, .3, .5, .8, .9, .8, .6, .4, .2], visitedBy: 421,
    ),
    Place(
      id: 'amazone', name: 'Place de l’Amazone', kind: PlaceKind.nightlife, scene: Scene.stage, area: 'Cotonou, centre',
      minutes: 9, rideFrom: 700, lat: 6.3612, lng: 2.4185, entry: 'Selon l’événement', hours: 'Selon l’événement',
      description: 'La grande esplanade de Cotonou, au pied de la statue de l’Amazone : concerts et festivals.',
      crowdByHour: [.3, .4, .6, .85, .95, .95, .9, .8, .6], visitedBy: 2104,
    ),
    Place(
      id: 'ouidah', name: 'Porte du Non-Retour', kind: PlaceKind.culture, scene: Scene.beach, area: 'Ouidah, plage',
      minutes: 50, rideFrom: 4500, lat: 6.3236, lng: 2.0890, entry: 'Accès libre', hours: 'Toute la journée',
      description: 'Mémorial de la traite négrière, au bout de la Route des Esclaves. Lieu central des Vodun Days.',
      crowdByHour: [.4, .3, .2, .1, .05, .05, .05, .05, .05], visitedBy: 640,
    ),
  ];

  static final events = [
    WamiEvent(
      id: 'weloveeya-2026', name: 'WeLovEya 2026', kind: 'Festival', scene: Scene.stage,
      start: DateTime(2026, 12, 26, 17), end: DateTime(2026, 12, 27, 23), placeId: 'amazone', venue: 'Place de l’Amazone, Cotonou',
      organizer: 'WeLovEya', going: 2104,
      description: 'Le festival de fin d’année à Cotonou : deux soirées de concerts en plein air.',
      tickets: const [
        TicketType(id: 'pass-26', name: 'Pass vendredi 26', price: 5000, left: 420),
        TicketType(id: 'pass-27', name: 'Pass samedi 27', price: 5000, left: 180),
        TicketType(id: 'pass-2j', name: 'Pass 2 jours', price: 8000, left: 95),
      ],
    ),
    WamiEvent(
      id: 'vodun-days-2027', name: 'Vodun Days 2027', kind: 'Culture', scene: Scene.market,
      start: DateTime(2027, 1, 2, 10), end: DateTime(2027, 1, 9, 22), placeId: 'ouidah', venue: 'Ouidah, plage et Route des Esclaves',
      organizer: 'Ministère du Tourisme', going: 640,
      description: 'Une semaine de cérémonies, de danses et de concerts autour de la fête du Vodun du 10 janvier.',
      tickets: const [TicketType(id: 'acces', name: 'Accès au site', price: 2000, left: 1500)],
    ),
  ];

  static final List<Post> posts = [
    const Post(id: 'p1', author: joel, placeId: 'ganvie', scene: Scene.lagoon, caption: 'Pirogue au lever du soleil, silence total.', when: 'Y était dimanche', likes: 312, followedBy: 'Kevin',
      comments: [Comment(author: aicha, text: 'Il faut que j’y aille !', when: '2 h')]),
    const Post(id: 'p2', author: aicha, placeId: 'fidjrosse', scene: Scene.beach, caption: 'Coucher de soleil et brochettes, la meilleure soirée.', when: 'Y était hier', likes: 1248),
    const Post(id: 'p3', author: sena, placeId: 'saveurs', scene: Scene.maquis, caption: 'Le poisson braisé est incroyable.', when: 'Y était samedi', likes: 214, followedBy: 'Joël'),
    const Post(id: 'p4', author: rodrigue, placeId: 'dantokpa', scene: Scene.market, caption: 'Trouvé mes pagnes pour les fêtes.', when: 'Y était vendredi', likes: 98),
    const Post(id: 'p5', author: kevin, placeId: 'amazone', scene: Scene.stage, caption: 'Les répétitions de WeLovEya ont commencé !', when: 'Y était ce soir', likes: 689),
  ];

  static const stories = [
    Story(id: 's1', label: 'WeLovEya', scene: Scene.stage, postIds: ['p5']),
    Story(id: 's2', label: 'Vodun Days', scene: Scene.market, postIds: ['p4']),
    Story(id: 's3', label: 'Sunset', scene: Scene.beach, postIds: ['p2']),
    Story(id: 's4', label: 'Haie Vive', scene: Scene.maquis, postIds: ['p3'], seen: true),
    Story(id: 's5', label: 'Ganvié', scene: Scene.lagoon, postIds: ['p1'], seen: true),
  ];

  static Place placeById(String id) => places.firstWhere((p) => p.id == id, orElse: () => places.first);
}

class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({this.latency = const Duration(milliseconds: 400)});
  final Duration latency;
  final Map<String, Post> _posts = {for (final p in Demo.posts) p.id: p};

  Future<void> _wait() => Future<void>.delayed(latency);

  @override
  Future<Result<List<Post>>> feed({required bool following, String? mood}) async {
    await _wait();
    var list = _posts.values.toList();
    if (following) list = list.where((p) => p.author.id == 'joel' || p.author.id == 'kevin').toList();
    final kind = switch (mood) {
      'Plage' => PlaceKind.beach,
      'Maquis' => PlaceKind.maquis,
      'Concerts' => PlaceKind.nightlife,
      _ => null,
    };
    if (kind != null) list = list.where((p) => Demo.placeById(p.placeId).kind == kind).toList();
    return Ok(list);
  }

  @override
  Future<Result<List<Story>>> tonight() async => const Ok(Demo.stories);

  @override
  Future<Result<List<WamiEvent>>> events() async => Ok(Demo.events);

  @override
  Future<Result<List<Place>>> places() async => const Ok(Demo.places);

  @override
  Future<Result<Place>> place(String id) async {
    await _wait();
    return Ok(Demo.placeById(id));
  }

  @override
  Future<Result<WamiEvent>> event(String id) async {
    await _wait();
    final e = Demo.events.where((e) => e.id == id).firstOrNull;
    return e == null ? const Err(UnavailableFailure('Événement introuvable.')) : Ok(e);
  }

  @override
  Future<Result<Post>> post(String id) async {
    final p = _posts[id];
    return p == null ? const Err(UnavailableFailure('Publication supprimée.')) : Ok(p);
  }

  @override
  Future<Result<List<Post>>> postsAt(String placeId) async => Ok(_posts.values.where((p) => p.placeId == placeId).toList());

  @override
  Future<Result<List<Post>>> postsBy(String personId) async {
    final mine = _posts.values.where((p) => p.author.id == personId).toList();
    // Démo : le profil de l'utilisateur montre quelques sorties.
    return Ok(personId == 'me' ? _posts.values.take(4).toList() : mine);
  }

  @override
  Future<Result<Person>> person(String id) async {
    final p = Demo.people.where((p) => p.id == id).firstOrNull;
    return p == null ? const Err(UnavailableFailure('Profil introuvable.')) : Ok(p);
  }

  @override
  Future<Result<Post>> toggleLike(String postId) async {
    final p = _posts[postId];
    if (p == null) return const Err(UnavailableFailure());
    final next = p.copyWith(liked: !p.liked, likes: p.likes + (p.liked ? -1 : 1));
    _posts[postId] = next;
    return Ok(next);
  }

  @override
  Future<Result<Post>> comment(String postId, String text) async {
    final p = _posts[postId];
    if (p == null) return const Err(UnavailableFailure());
    final t = text.trim();
    if (t.isEmpty) return const Err(ValidationFailure('Écrivez un commentaire.'));
    final next = p.copyWith(comments: [...p.comments, Comment(author: Demo.me, text: t, when: 'À l’instant')]);
    _posts[postId] = next;
    return Ok(next);
  }

  @override
  Future<Result<SearchResults>> search(String query) async {
    await _wait();
    final q = _norm(query);
    if (q.isEmpty) return const Ok(SearchResults());
    bool hit(String s) => _norm(s).contains(q);
    return Ok(SearchResults(
      places: Demo.places.where((p) => hit(p.name) || hit(p.area) || hit(p.kind.label)).toList(),
      events: Demo.events.where((e) => hit(e.name) || hit(e.venue)).toList(),
      people: Demo.people.where((p) => p.id != 'me' && (hit(p.name) || hit(p.handle ?? ''))).toList(),
    ));
  }

  @override
  Future<Result<(Person, Place)?>> sharedWish() async => Ok((Demo.kevin, Demo.placeById('ganvie')));

  @override
  Future<Result<Place?>> lastVisit() async => Ok(Demo.placeById('ganvie'));

  static String _norm(String s) {
    const from = 'àâäéèêëîïôöùûüçœ';
    const to = 'aaaeeeeiioouuuco';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().trim().split('')) {
      final i = from.indexOf(ch);
      b.write(i < 0 ? ch : to[i]);
    }
    return b.toString();
  }
}
