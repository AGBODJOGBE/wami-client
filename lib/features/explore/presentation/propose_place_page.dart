import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/adaptive/haptics.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_colors.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/widgets/city_map.dart';
import '../../../core/widgets/wami_field.dart';
import '../../../core/widgets/wami_icon.dart';
import '../../../core/widgets/wami_page.dart';
import '../../../shared/domain/entities.dart';

/// 3.5 Proposer un lieu : photos, nom, catégorie, adresse, description.
/// Envoyé à la modération (`POST /place-proposals`), publié après validation.
class ProposePlacePage extends StatefulWidget {
  const ProposePlacePage({super.key});

  @override
  State<ProposePlacePage> createState() => _ProposePlacePageState();
}

class _ProposePlacePageState extends State<ProposePlacePage> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _about = TextEditingController();
  PlaceKind? _kind;
  int _photos = 0;
  bool _sending = false;

  bool get _ready => _name.text.trim().length >= 3 && _kind != null && _address.text.trim().isNotEmpty && _photos > 0;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    WamiHaptics.success(context);
    await showWamiAlert<void>(
      context,
      title: 'Merci !',
      message: 'Ta proposition est envoyée. Tu seras prévenu dès qu’elle est publiée (sous 48 h en général), avec 20 points en plus.',
      actions: const [WamiDialogAction(label: 'OK', value: null, isDefault: true)],
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return WamiPage(
      title: 'Proposer un lieu',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Text('Photos (au moins une)', style: WamiText.footnote.copyWith(color: c.muted)),
          const SizedBox(height: 8),
          SizedBox(
            height: 96,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < _photos; i++)
                  Container(
                    width: 96,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(color: WamiColors.accent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                    child: const Center(child: WamiIcon(WamiIcons.image, color: WamiColors.orange)),
                  ),
                // À brancher : sélecteur de photos du système (image_picker, à valider).
                InkWell(
                  onTap: () => setState(() => _photos++),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 96,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: c.line, width: 1.5)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      WamiIcon(WamiIcons.camera, color: c.ink),
                      const SizedBox(height: 4),
                      Text('Ajouter', style: TextStyle(fontSize: 12.5, color: c.ink)),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          WamiField(controller: _name, hint: 'Nom du lieu', semanticLabel: 'Nom du lieu', textCapitalization: TextCapitalization.words, onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Text('Catégorie', style: WamiText.footnote.copyWith(color: c.muted)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final k in PlaceKind.values)
              ChoiceChip(
                label: Text(k.label),
                selected: _kind == k,
                showCheckmark: false,
                onSelected: (_) => setState(() => _kind = k),
                shape: const StadiumBorder(),
                selectedColor: WamiColors.nuit,
                labelStyle: TextStyle(color: _kind == k ? Colors.white : c.ink, fontWeight: FontWeight.w700),
              ),
          ]),
          const SizedBox(height: 12),
          Text('Où ?', style: WamiText.footnote.copyWith(color: c.muted)),
          const SizedBox(height: 8),
          // À brancher : vraie carte avec épingle déplaçable (google_maps_flutter).
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 140,
              child: CityMap(children: const [
                MapMarker(at: Offset(.5, .45), size: Size(44, 44), child: WamiIcon(WamiIcons.pin, size: 40, color: WamiColors.orange)),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          WamiField(controller: _address, prefix: WamiIcon(WamiIcons.pin, size: 20, color: c.ink), hint: 'Quartier, ville (ex. Djègbadji, Ouidah)', semanticLabel: 'Adresse', onChanged: (_) => setState(() {})),
          const SizedBox(height: 4),
          Text('Déplace l’épingle si besoin.', style: WamiText.caption.copyWith(color: c.muted)),
          const SizedBox(height: 12),
          TextField(
            controller: _about,
            maxLines: 4,
            maxLength: 300,
            decoration: InputDecoration(
              hintText: 'Pourquoi y aller ? Ce qu’on y trouve, les prix…',
              filled: true,
              fillColor: c.bg2,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
          ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const WamiIcon(WamiIcons.gift, size: 16, color: WamiColors.orange),
            const SizedBox(width: 8),
            Expanded(child: Text('L’équipe WAMI vérifie sous 48 h. +20 points si le lieu est publié.', style: WamiText.footnote.copyWith(color: c.muted))),
          ]),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: 'Envoyer la proposition', loading: _sending, onPressed: _ready ? _send : null),
    );
  }
}
