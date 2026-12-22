import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive/buttons.dart';
import '../../../core/adaptive/dialogs.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/wami_text.dart';
import '../../../core/widgets/wami_page.dart';
import '../domain/community.dart';

/// 6.6 Signaler (anonyme) : motif, détails facultatifs. Traité par la
/// modération dans le back-office.
class ReportPage extends StatefulWidget {
  const ReportPage({super.key, required this.subject});
  final String subject;

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  static const _reasons = ['Faux profil ou usurpation', 'Harcèlement ou menaces', 'Contenu choquant', 'Arnaque ou fraude', 'Comportement dangereux en course', 'Autre'];
  final _details = TextEditingController();
  String? _reason;
  bool _sending = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    await GetIt.I<CommunityRepository>().report(subject: widget.subject, reason: _reason!, details: _details.text);
    if (!mounted) return;
    showWamiToast(context, 'Merci. Votre signalement est anonyme et sera examiné sous 24 h.');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return WamiPage(
      title: 'Signaler',
      close: true,
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Text('Que se passe-t-il ? (${widget.subject})', style: WamiText.headline.copyWith(color: c.ink)),
          const SizedBox(height: 4),
          Text('La personne ne saura pas que c’est vous.', style: TextStyle(color: c.muted)),
          const SizedBox(height: 12),
          for (final r in _reasons)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(r),
              selected: _reason == r,
              leading: Icon(_reason == r ? Icons.check_circle : Icons.circle_outlined, color: _reason == r ? c.tint : c.muted),
              onTap: () => setState(() => _reason = r),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _details,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Détails (facultatif)',
              filled: true,
              fillColor: c.bg2,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 90),
        ],
      ),
      bottom: WamiButton(label: 'Envoyer le signalement', loading: _sending, onPressed: _reason == null ? null : _send),
    );
  }
}
