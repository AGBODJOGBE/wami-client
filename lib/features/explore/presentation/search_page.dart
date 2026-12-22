import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/back_button.dart';
import '../../../core/adaptive/segmented.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/scene_image.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../shared/domain/catalog_repository.dart';
import '../../../shared/domain/entities.dart';

/// 3.2 Recherche : lieux, événements, personnes. Suggestions quand le champ est vide.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _repo = GetIt.I<CatalogRepository>();
  final _q = TextEditingController();
  Timer? _debounce;
  SearchResults _res = const SearchResults();
  bool _busy = false;
  String _tab = 'all';

  static const _suggestions = ['plage', 'maquis', 'WeLovEya', 'Ganvié', 'Ouidah'];

  void _changed(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      setState(() => _busy = true);
      final r = await _repo.search(v);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _res = r.valueOrNull ?? const SearchResults();
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final showPlaces = _tab == 'all' || _tab == 'places';
    final showEvents = _tab == 'all' || _tab == 'events';
    final showPeople = _tab == 'all' || _tab == 'people';
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  const WamiBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _q,
                      autofocus: true,
                      onChanged: _changed,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Lieu, événement, personne…',
                        prefixIcon: Padding(padding: const EdgeInsets.all(12), child: WamiIcon(WamiIcons.search, size: 20, color: c.muted)),
                        filled: true,
                        fillColor: c.bg2,
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: WamiSegmented<String>(
                values: const ['all', 'places', 'events', 'people'],
                labels: const ['Tout', 'Lieux', 'Événements', 'Personnes'],
                selected: _tab,
                onChanged: (v) => setState(() => _tab = v),
              ),
            ),
            Expanded(
              child: _q.text.trim().isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const SectionTitle('Recherches populaires'),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final s in _suggestions)
                            ActionChip(
                              label: Text(s),
                              onPressed: () {
                                _q.text = s;
                                _changed(s);
                              },
                            ),
                        ]),
                      ],
                    )
                  : _busy && _res.isEmpty
                      ? const Loading()
                      : _res.isEmpty
                          ? EmptyState(text: 'Aucun résultat pour « ${_q.text.trim()} ».\nProposez ce lieu à la communauté.', action: 'Proposer un lieu', onAction: () => context.push('/proposer-lieu'))
                          : ListView(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              children: [
                                if (showPlaces)
                                  for (final p in _res.places) _PlaceTile(place: p),
                                if (showEvents)
                                  for (final e in _res.events)
                                    ListTile(
                                      leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 52, height: 52, child: SceneImage(e.scene))),
                                      title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      subtitle: Text('${Fmt.range(e.start, e.end)} · ${e.venue}'),
                                      onTap: () => context.push('/evenement/${e.id}'),
                                    ),
                                if (showPeople)
                                  for (final u in _res.people)
                                    ListTile(
                                      leading: Avatar(u, size: 46),
                                      title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      subtitle: Text('@${u.handle}'),
                                      onTap: () => context.push('/u/${u.id}'),
                                    ),
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile({required this.place});
  final Place place;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 52, height: 52, child: SceneImage(place.scene))),
      title: Text(place.name, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('${place.kind.label} · ${place.area} · ${Fmt.minutes(place.minutes)}'),
      onTap: () => context.push('/lieu/${place.id}'),
    );
  }
}
