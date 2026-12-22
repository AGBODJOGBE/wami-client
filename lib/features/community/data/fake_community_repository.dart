import '../../../core/error/failures.dart';
import '../../../core/utils/result.dart';
import '../../../shared/data/fake_catalog.dart';
import '../domain/community.dart';

class FakeCommunityRepository implements CommunityRepository {
  final Map<String, Conversation> _c = {
    'kevin': const Conversation(id: 'kevin', person: Demo.kevin, unread: 2, messages: [
      Message(fromMe: false, text: 'Tu viens à Ganvié samedi ?', time: '09:12'),
      Message(fromMe: false, text: 'On part à 8 h 30 de Vèdoko', time: '09:13'),
    ]),
    'joel': const Conversation(id: 'joel', person: Demo.joel, messages: [
      Message(fromMe: true, text: 'Merci pour l’adresse du maquis !', time: 'hier'),
      Message(fromMe: false, text: 'Avec plaisir, prends la carpe 😄', time: 'hier'),
    ]),
    'romuald': const Conversation(id: 'romuald', person: Demo.romuald, messages: [
      Message(fromMe: false, text: 'Je suis devant la pharmacie.', time: '20:41'),
    ]),
    'rodrigue': const Conversation(id: 'rodrigue', person: Demo.rodrigue, isRequest: true, unread: 1, messages: [
      Message(fromMe: false, text: 'Salut ! Je t’ai vue à WeLovEya l’an dernier.', time: '11:02'),
      Message(fromMe: false, text: 'Photo', time: '11:03', isPhoto: true),
    ]),
  };
  final Set<String> _following = {'joel', 'kevin'};

  @override
  Future<Result<List<Conversation>>> conversations() async => Ok(_c.values.toList());

  @override
  Future<Result<Conversation>> conversation(String id) async {
    final c = _c[id] ?? (Demo.people.any((p) => p.id == id) ? Conversation(id: id, person: Demo.people.firstWhere((p) => p.id == id), messages: const []) : null);
    if (c == null) return const Err(UnavailableFailure('Conversation introuvable.'));
    _c[id] = c.copyWith(unread: 0);
    return Ok(_c[id]!);
  }

  @override
  Future<Result<Conversation>> send(String id, String text) async {
    final c = _c[id];
    final t = text.trim();
    if (c == null || t.isEmpty) return const Err(ValidationFailure('Message vide.'));
    if (c.isRequest) return const Err(ValidationFailure('Acceptez la demande pour répondre.'));
    final now = DateTime.now();
    final next = c.copyWith(messages: [...c.messages, Message(fromMe: true, text: t, time: '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}')]);
    _c[id] = next;
    return Ok(next);
  }

  @override
  Future<Result<Conversation>> accept(String id) async {
    final c = _c[id];
    if (c == null) return const Err(UnavailableFailure());
    final next = c.copyWith(isRequest: false);
    _c[id] = next;
    return Ok(next);
  }

  @override
  Future<Result<void>> decline(String id) async {
    _c.remove(id);
    return const Ok(null);
  }

  @override
  Future<Result<bool>> toggleFollow(String personId) async {
    if (!_following.remove(personId)) _following.add(personId);
    return Ok(_following.contains(personId));
  }

  @override
  bool isFollowing(String personId) => _following.contains(personId);

  @override
  Future<Result<void>> report({required String subject, required String reason, String? details}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return const Ok(null);
  }
}
