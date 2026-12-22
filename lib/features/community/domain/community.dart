import 'package:equatable/equatable.dart';

import '../../../core/utils/result.dart';
import '../../../shared/domain/entities.dart';

class Message extends Equatable {
  const Message({required this.fromMe, required this.text, required this.time, this.isPhoto = false});
  final bool fromMe;
  final String text;
  final String time;
  final bool isPhoto;

  @override
  List<Object?> get props => [fromMe, text, time, isPhoto];
}

class Conversation extends Equatable {
  const Conversation({required this.id, required this.person, required this.messages, this.unread = 0, this.isRequest = false});
  final String id;
  final Person person;
  final List<Message> messages;
  final int unread;

  /// Demande d'une personne que vous ne suivez pas : photos floutées et
  /// réponse impossible tant que vous n'avez pas accepté.
  final bool isRequest;

  Conversation copyWith({List<Message>? messages, bool? isRequest, int? unread}) =>
      Conversation(id: id, person: person, messages: messages ?? this.messages, unread: unread ?? this.unread, isRequest: isRequest ?? this.isRequest);

  @override
  List<Object?> get props => [id, messages, unread, isRequest];
}

/// `/conversations`, `/conversations/{id}/messages`, `/message-requests/{id}/accept|decline`,
/// `/users/{id}/follow`, `/users/{id}/block`, `/reports`.
abstract interface class CommunityRepository {
  Future<Result<List<Conversation>>> conversations();
  Future<Result<Conversation>> conversation(String id);
  Future<Result<Conversation>> send(String id, String text);
  Future<Result<Conversation>> accept(String id);
  Future<Result<void>> decline(String id);
  Future<Result<bool>> toggleFollow(String personId);
  bool isFollowing(String personId);
  Future<Result<void>> report({required String subject, required String reason, String? details});
}
