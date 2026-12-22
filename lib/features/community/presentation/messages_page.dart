import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/community.dart';

/// 6.4 Messages : discussions, et demandes des personnes que vous ne suivez pas.
class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final _repo = GetIt.I<CommunityRepository>();
  List<Conversation>? _all;
  bool _requests = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await _repo.conversations();
    if (mounted) setState(() => _all = r.valueOrNull ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final all = _all;
    final requests = all?.where((x) => x.isRequest).length ?? 0;
    final list = all?.where((x) => x.isRequest == _requests).toList() ?? const <Conversation>[];
    return WamiPage(
      title: 'Messages',
      body: Column(
        children: [
          const SizedBox(height: 8),
          WamiSegmented<bool>(
            values: const [false, true],
            labels: ['Discussions', requests > 0 ? 'Demandes ($requests)' : 'Demandes'],
            selected: _requests,
            onChanged: (v) => setState(() => _requests = v),
          ),
          const SizedBox(height: 8),
          if (_requests)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text('Personnes que vous ne suivez pas. Elles ne savent pas si vous avez lu leur message.', style: TextStyle(fontSize: 13, color: c.muted)),
            ),
          Expanded(
            child: all == null
                ? const Loading()
                : list.isEmpty
                    ? EmptyState(text: _requests ? 'Aucune demande.' : 'Aucune discussion. Écrivez à quelqu’un depuis son profil.')
                    : ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const Divider(indent: 72),
                        itemBuilder: (context, i) {
                          final cv = list[i];
                          final last = cv.messages.isEmpty ? null : cv.messages.last;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Avatar(cv.person, size: 52),
                            title: Text(cv.person.name, style: TextStyle(fontWeight: cv.unread > 0 ? FontWeight.w800 : FontWeight.w600)),
                            subtitle: Text(last == null ? '' : (last.isPhoto ? 'Photo' : last.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text(last?.time ?? '', style: TextStyle(fontSize: 12, color: c.muted)),
                              if (cv.unread > 0)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(color: WamiColors.orange, borderRadius: BorderRadius.circular(10)),
                                  child: Text('${cv.unread}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                                ),
                            ]),
                            onTap: () async {
                              await context.push('/messages/${cv.id}');
                              await _load();
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
