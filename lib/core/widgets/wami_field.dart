import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme_context.dart';
import '../theme/wami_colors.dart';

/// Champ WAMI : boîte arrondie, préfixe séparé (drapeau +229, icône…),
/// bord orange quand il a le focus. Même rendu sur iPhone et Android ;
/// le clavier, la sélection et la saisie automatique restent ceux du système.
class WamiField extends StatefulWidget {
  const WamiField({
    super.key,
    required this.controller,
    this.prefix,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.inputFormatters,
    this.semanticLabel,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final Widget? prefix;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final String? semanticLabel;
  final TextCapitalization textCapitalization;
  final bool autofocus;

  @override
  State<WamiField> createState() => _WamiFieldState();
}

class _WamiFieldState extends State<WamiField> {
  late final FocusNode _focus = widget.focusNode ?? FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    widget.controller.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_refresh);
    widget.controller.removeListener(_refresh);
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final active = _focus.hasFocus || widget.controller.text.isNotEmpty;
    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: active ? c.card : c.bg2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _focus.hasFocus ? WamiColors.accent : (active ? c.line : Colors.transparent), width: 1.5),
      ),
      child: Row(
        children: [
          if (widget.prefix != null) ...[
            DefaultTextStyle.merge(style: TextStyle(fontWeight: FontWeight.w700, color: c.ink), child: widget.prefix!),
            Container(width: 1, height: 26, margin: const EdgeInsets.symmetric(horizontal: 12), color: c.line),
          ],
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              autofocus: widget.autofocus,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              autofillHints: widget.autofillHints,
              textCapitalization: widget.textCapitalization,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              inputFormatters: widget.inputFormatters,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: c.ink, letterSpacing: 0.3),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: widget.hint,
                hintStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: c.muted, letterSpacing: 0),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
