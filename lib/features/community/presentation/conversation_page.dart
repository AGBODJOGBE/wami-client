import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/community.dart';

/// 6.5 Conversation. Pour une demande : photos floutées et pas de réponse
/// possible avant d'accepter (protection contre les messages non voulus).
class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key, required this.conversationId});
  final String conversationId;

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final _repo = GetIt.I<CommunityRepository>();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Conversation? _c;

  @override
  void initState() {
    super.initState();
    _repo.conversation(widget.conversationId).then((r) {
      if (mounted) setState(() => _c = r.valueOrNull);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final r = await _repo.send(widget.conversationId, _input.text);
    if (!mounted) return;
    r.fold((f) => showWamiToast(context, f.message), (cv) {
      _input.clear();
      setState(() => _c = cv);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final cv = _c;
    if (cv == null) return const WamiPage(title: 'Message', body: Loading());
    // Démo : Kevin organise la sortie de groupe g1, son invitation apparaît dans la discussion.
    final invite = cv.person.id == 'kevin';
    return WamiPage(
      title: cv.person.name,
      actions: [
        Semantics(
          button: true,
          label: 'Profil de ${cv.person.name}',
          child: GestureDetector(onTap: () => context.push('/u/${cv.person.id}'), child: Padding(padding: const EdgeInsets.only(right: 8), child: Avatar(cv.person, size: 34))),
        ),
      ],
      padBody: false,
      body: Column(
        children: [
          if (cv.isRequest)
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: c.bg2, borderRadius: BorderRadius.circular(18)),
              child: Column(children: [
                Text('${cv.person.name} veut t’écrire', style: TextStyle(fontWeight: FontWeight.w700, color: c.ink)),
                const SizedBox(height: 4),
                Text('Accepte pour répondre et voir les photos. Il ne saura pas que tu as lu.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.muted)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: WamiButton.secondary(label: 'Refuser', onPressed: () async {
                      await _repo.decline(cv.id);
                      if (context.mounted) context.pop();
                    }),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: WamiButton(label: 'Accepter', onPressed: () async {
                      final r = await _repo.accept(cv.id);
                      if (mounted) setState(() => _c = r.valueOrNull ?? cv);
                    }),
                  ),
                ]),
                TextButton(onPressed: () => context.push('/signaler', extra: 'messages de ${cv.person.name}'), child: Text('Signaler', style: TextStyle(color: Theme.of(context).colorScheme.error))),
              ]),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              reverse: true,
              padding: const EdgeInsets.all(12),
              itemCount: cv.messages.length + 1,
              itemBuilder: (context, i) {
                if (i == cv.messages.length) {
                  return Column(children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text('Actif il y a 5 min · Aujourd’hui', style: TextStyle(fontSize: 12, color: c.muted)),
                    ),
                    if (invite) const _InviteCard(),
                  ]);
                }
                final m = cv.messages[cv.messages.length - 1 - i];
                final bubble = Align(
                  alignment: m.fromMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    padding: m.isPhoto ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: m.fromMe ? WamiColors.accent : c.bg2,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(m.fromMe ? 20 : 6),
                        bottomRight: Radius.circular(m.fromMe ? 6 : 20),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: m.isPhoto
                        ? SizedBox(
                            width: 200,
                            height: 160,
                            child: cv.isRequest
                                ? ImageFiltered(
                                    imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                                    child: const SceneImage(Scene.stage),
                                  )
                                : const SceneImage(Scene.stage),
                          )
                        : Text(m.text, style: TextStyle(color: m.fromMe ? WamiColors.nuit : c.ink, fontSize: 15.5)),
                  ),
                );
                return Column(
                  crossAxisAlignment: m.fromMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    bubble,
                    if (m.time.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Text(m.time, style: TextStyle(fontSize: 11, color: c.muted))),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
              child: Row(children: [
                IconButton(
                  tooltip: 'Envoyer une photo',
                  onPressed: cv.isRequest ? null : () => showWamiToast(context, 'Photos : bientôt disponible'),
                  icon: WamiIcon(WamiIcons.camera, color: c.ink),
                ),
                Expanded(
                  child: TextField(
                    controller: _input,
                    enabled: !cv.isRequest,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: cv.isRequest ? 'Accepte pour répondre' : 'Message…',
                      isDense: true,
                      filled: true,
                      fillColor: c.bg2,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                IconButton(tooltip: 'Envoyer', onPressed: cv.isRequest ? null : _send, icon: const WamiIcon(WamiIcons.send, color: WamiColors.orange)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

/// Invitation de groupe partagée dans la discussion (5.2).
class _InviteCard extends StatelessWidget {
  const _InviteCard();

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => context.push('/invitation/g1'),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: c.line)),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(14), child: const SizedBox(width: 60, height: 60, child: SceneImage(Scene.lagoon))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Invitation · sortie de groupe', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.muted)),
                  Text('Ganvié · dim. 9 h', style: TextStyle(fontWeight: FontWeight.w800, color: c.ink)),
                  Text('3 / 6 places · ≈ 1 300 F chacun', style: TextStyle(fontSize: 12.5, color: c.muted)),
                ]),
              ),
              WamiIcon(WamiIcons.chev, size: 16, color: c.muted),
            ]),
          ),
        ),
      ),
    );
  }
}
