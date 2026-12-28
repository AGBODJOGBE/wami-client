import '../../core/utils/result.dart';
import 'entities.dart';

/// Contenus publics : lieux, événements, publications, personnes.
/// Routes : `/feed`, `/tonight`, `/places/{id}`, `/events/{id}`, `/posts/{id}`,
/// `/search`, `/users/{id}` (cahier des charges, section 12.2).
abstract interface class CatalogRepository {
  Future<Result<List<Post>>> feed({required bool following, String? mood});
  Future<Result<List<Story>>> tonight();
  Future<Result<List<WamiEvent>>> events();
  Future<Result<List<Place>>> places();
  Future<Result<Place>> place(String id);
  Future<Result<WamiEvent>> event(String id);
  Future<Result<Post>> post(String id);
  Future<Result<List<Post>>> postsAt(String placeId);
  Future<Result<List<Post>>> postsBy(String personId);
  Future<Result<Person>> person(String id);
  Future<Result<Post>> toggleLike(String postId);
  Future<Result<Post>> comment(String postId, String text);
  Future<Result<SearchResults>> search(String query);

  /// « Kevin a la même envie que vous » : personne + lieu en commun.
  Future<Result<(Person, Place)?>> sharedWish();

  /// Dernier lieu atteint par une course WAMI terminée et pas encore partagé
  /// (RG-69 : proposé une fois, pendant 48 h). `null` sinon.
  Future<Result<Place?>> lastVisit();
}

class SearchResults {
  const SearchResults({this.places = const [], this.events = const [], this.people = const []});
  final List<Place> places;
  final List<WamiEvent> events;
  final List<Person> people;

  bool get isEmpty => places.isEmpty && events.isEmpty && people.isEmpty;
}
