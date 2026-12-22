import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Jeu d'icônes WAMI (trait de 1,8 sur une grille de 24), identique sur iPhone
/// et Android pour garder l'identité de la marque. Repris du prototype.
///
/// Usage : `WamiIcon(WamiIcons.bell)`. La couleur suit `IconTheme` par défaut.
abstract final class WamiIcons {
  static const alert = 'alert';
  static const back = 'back';
  static const bed = 'bed';
  static const bell = 'bell';
  static const boat = 'boat';
  static const bolt = 'bolt';
  static const box = 'box';
  static const bus = 'bus';
  static const cal = 'cal';
  static const camera = 'camera';
  static const car = 'car';
  static const check = 'check';
  static const chev = 'chev';
  static const clock = 'clock';
  static const comment = 'comment';
  static const compass = 'compass';
  static const data = 'data';
  static const dots = 'dots';
  static const edit = 'edit';
  static const eyeoff = 'eyeoff';
  static const flag = 'flag';
  static const food = 'food';
  static const gear = 'gear';
  static const gift = 'gift';
  static const globe = 'globe';
  static const go = 'go';
  static const heart = 'heart';
  static const help = 'help';
  static const home = 'home';
  static const image = 'image';
  static const lock = 'lock';
  static const logout = 'logout';
  static const map = 'map';
  static const minus = 'minus';
  static const moon = 'moon';
  static const moto = 'moto';
  static const msg = 'msg';
  static const people = 'people';
  static const phone = 'phone';
  static const pin = 'pin';
  static const plus = 'plus';
  static const radar = 'radar';
  static const route = 'route';
  static const search = 'search';
  static const send = 'send';
  static const share = 'share';
  static const shield = 'shield';
  static const star = 'star';
  static const sun = 'sun';
  static const swap = 'swap';
  static const ticket = 'ticket';
  static const tri = 'tri';
  static const user = 'user';
  static const users = 'users';
  static const van = 'van';
  static const verified = 'verified';
  static const wallet = 'wallet';
  static const work = 'work';
  static const x = 'x';
}

class WamiIcon extends StatelessWidget {
  const WamiIcon(this.name, {super.key, this.size, this.color, this.strokeWidth = 1.8, this.semanticLabel});

  final String name;
  final double? size;
  final Color? color;
  final double strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    final inner = _paths[name];
    assert(inner != null, 'Icône inconnue : $name');
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" '
        'stroke-width="$strokeWidth" stroke-linecap="round" stroke-linejoin="round">${inner ?? ''}</svg>';
    final icon = SvgPicture.string(svg, width: s, height: s, theme: SvgTheme(currentColor: c));
    if (semanticLabel == null) return ExcludeSemantics(child: icon);
    return Semantics(label: semanticLabel, child: icon);
  }

  static const Map<String, String> _paths = {
    'alert': '<path d="M12 3l10 18H2z"/><path d="M12 10v4M12 17h.01"/>',
    'back': '<path d="M15 5l-7 7 7 7"/>',
    'bed': '<path d="M3 18V7M3 13h18v5M21 18v-3a3 3 0 00-3-3h-7v1"/><circle cx="7" cy="10" r="2"/>',
    'bell': '<path d="M6 16V11a6 6 0 0112 0v5l2 2H4z"/><path d="M10 20a2 2 0 004 0"/>',
    'boat': '<path d="M3 15c3 3 15 3 18 0"/><path d="M12 4v9M12 5l5 6h-5"/>',
    'bolt': '<path d="M13 2L4 14h7l-1 8 9-12h-7z"/>',
    'box': '<path d="M3 7l9-4 9 4v10l-9 4-9-4z"/><path d="M3 7l9 4 9-4M12 11v10"/>',
    'bus': '<rect x="4" y="3" width="16" height="15" rx="3"/><path d="M4 11h16M8 18v2M16 18v2"/><circle cx="8" cy="14.5" r="1"/><circle cx="16" cy="14.5" r="1"/>',
    'cal': '<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/>',
    'camera': '<path d="M4 7h3l2-3h6l2 3h3v13H4z"/><circle cx="12" cy="13" r="4"/>',
    'car': '<path d="M3 16v-4l2-5h14l2 5v4z"/><circle cx="7.5" cy="16.5" r="1.5"/><circle cx="16.5" cy="16.5" r="1.5"/>',
    'check': '<path d="M5 12l5 5 9-10"/>',
    'chev': '<path d="M9 5l7 7-7 7"/>',
    'clock': '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
    'comment': '<path d="M4 5h16v11H9l-5 4z"/>',
    'compass': '<circle cx="12" cy="12" r="9"/><path d="M15.5 8.5l-2 5-5 2 2-5z"/>',
    'data': '<path d="M4 18h3v-6H4zM10.5 18h3V8h-3zM17 18h3V4h-3z"/>',
    'dots': '<circle cx="5" cy="12" r="1.3"/><circle cx="12" cy="12" r="1.3"/><circle cx="19" cy="12" r="1.3"/>',
    'edit': '<path d="M4 20h4L19 9l-4-4L4 16z"/>',
    'eyeoff': '<path d="M3 3l18 18M10.6 6.1A9.6 9.6 0 0112 6c5 0 9 6 9 6a16 16 0 01-3 3.5M6.4 7.6C4.3 9.1 3 12 3 12s4 6 9 6a8.7 8.7 0 004-.9"/>',
    'flag': '<path d="M5 21V4h11l-2 4 2 4H5"/>',
    'food': '<path d="M7 3v8a2 2 0 002 2v8M11 3v6M5 3v6"/><path d="M17 21V3c-2 1-3 4-3 8h3"/>',
    'gear': '<circle cx="12" cy="12" r="3"/><path d="M12 2.5l2 2.6 3.2-.6.6 3.2 2.7 1.8-1.4 2.9 1.4 2.9-2.7 1.8-.6 3.2-3.2-.6-2 2.6-2-2.6-3.2.6-.6-3.2-2.7-1.8 1.4-2.9-1.4-2.9 2.7-1.8.6-3.2 3.2.6z"/>',
    'gift': '<rect x="3" y="8" width="18" height="4" rx="1"/><path d="M5 12v9h14v-9M12 8v13M12 8c-2-4-6-4-6-1.5S10 8 12 8zm0 0c2-4 6-4 6-1.5S14 8 12 8z"/>',
    'globe': '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
    'go': '<path d="M5 19c0-6 4-8 8-8h6"/><path d="M15 7l4 4-4 4"/>',
    'heart': '<path d="M12 20s-7-4.5-9-9a5 5 0 019-3 5 5 0 019 3c-2 4.5-9 9-9 9z"/>',
    'help': '<circle cx="12" cy="12" r="9"/><path d="M9.5 9.5a2.5 2.5 0 015 .5c0 1.5-2.5 2-2.5 3.5M12 17h.01"/>',
    'home': '<path d="M4 11l8-7 8 7v9H4z"/><path d="M10 20v-6h4v6"/>',
    'image': '<rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="9" cy="10" r="2"/><path d="M21 16l-5-5-9 9"/>',
    'lock': '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 018 0v4"/>',
    'logout': '<path d="M10 4H5v16h5M14 8l4 4-4 4M18 12H9"/>',
    'map': '<path d="M9 4L3 6v14l6-2 6 2 6-2V4l-6 2-6-2z"/><path d="M9 4v14M15 6v14"/>',
    'minus': '<path d="M5 12h14"/>',
    'moon': '<path d="M20 14.5A8 8 0 019.5 4 8 8 0 1020 14.5z"/>',
    'moto': '<circle cx="6" cy="16" r="3"/><circle cx="18" cy="16" r="3"/><path d="M6 16l4-6h4l4 6M10 10L9 7H7"/>',
    'msg': '<path d="M4 5h16v11H9l-5 4z"/><path d="M8 10h8M8 13h5"/>',
    'people': '<circle cx="12" cy="8" r="3.5"/><path d="M5 20c.8-3.5 3.5-5.5 7-5.5s6.2 2 7 5.5"/>',
    'phone': '<path d="M5 3h4l2 5-3 2a12 12 0 006 6l2-3 5 2v4a2 2 0 01-2 2A17 17 0 013 5a2 2 0 012-2z"/>',
    'pin': '<path d="M12 21s-7-6-7-11a7 7 0 0114 0c0 5-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/>',
    'plus': '<path d="M12 5v14M5 12h14"/>',
    'radar': '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><path d="M12 12l6-6"/>',
    'route': '<circle cx="6" cy="18" r="2.5"/><circle cx="18" cy="6" r="2.5"/><path d="M8.5 18H15a3 3 0 000-6H9a3 3 0 010-6h6.5"/>',
    'search': '<circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/>',
    'send': '<path d="M21 3L3 10l7 3 3 7z"/><path d="M10 13L21 3"/>',
    'share': '<path d="M4 13v7h16v-7"/><path d="M12 3v12M7 8l5-5 5 5"/>',
    'shield': '<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M9 12l2 2 4-4"/>',
    'star': '<path d="M12 3l2.6 5.6 6 .7-4.5 4.1 1.2 6L12 16.5 6.7 19.4l1.2-6L3.4 9.3l6-.7z"/>',
    'sun': '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>',
    'swap': '<path d="M7 4v16M3 8l4-4 4 4M17 20V4M13 16l4 4 4-4"/>',
    'ticket': '<path d="M4 7h16v3a2 2 0 000 4v3H4v-3a2 2 0 000-4z"/><path d="M14 8v8" stroke-dasharray="2 2"/>',
    'tri': '<circle cx="5" cy="17" r="2.5"/><circle cx="19" cy="17" r="2.5"/><path d="M5 17l4-8h7l3 8M9 9V6"/>',
    'user': '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-4 4-6 8-6s7 2 8 6"/>',
    'users': '<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20c.8-3.5 3.3-5 6.5-5s5.7 1.5 6.5 5"/><circle cx="17" cy="9" r="2.5"/><path d="M17 14.5c2.4.2 4 1.6 4.5 4.5"/>',
    'van': '<path d="M2 16V7h13l4 4h3v5z"/><circle cx="7" cy="17" r="1.5"/><circle cx="17" cy="17" r="1.5"/>',
    'verified': '<path d="M12 2l2.4 2 3.1-.3.9 3 2.6 1.8-1.2 2.9 1.2 2.9-2.6 1.8-.9 3-3.1-.3L12 22l-2.4-2-3.1.3-.9-3-2.6-1.8 1.2-2.9-1.2-2.9 2.6-1.8.9-3 3.1.3z"/><path d="M8.5 12l2.5 2.5 4.5-5"/>',
    'wallet': '<path d="M3 7h16a2 2 0 012 2v9a2 2 0 01-2 2H5a2 2 0 01-2-2z"/><path d="M3 7l12-4v4"/><circle cx="16.5" cy="13.5" r="1.3"/>',
    'work': '<rect x="3" y="7" width="18" height="13" rx="2"/><path d="M8 7V5h8v2"/>',
    'x': '<path d="M6 6l12 12M18 6L6 18"/>',
  };
}
