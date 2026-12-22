import 'package:flutter/material.dart';

import '../../shared/domain/entities.dart';
import '../theme/theme_context.dart';
import '../theme/wami_colors.dart';
import '../theme/wami_text.dart';
import 'wami_icon.dart';

/// Pastille ronde aux initiales (en attendant les photos de profil).
class Avatar extends StatelessWidget {
  const Avatar(this.person, {super.key, this.size = 36, this.ring = false});
  final Person person;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: person.name,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: person.color,
          shape: BoxShape.circle,
          border: ring ? Border.all(color: context.wami.bg, width: 2) : null,
        ),
        alignment: Alignment.center,
        child: ExcludeSemantics(
          child: Text(person.initials, style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w800, color: WamiColors.nuit)),
        ),
      ),
    );
  }
}

/// Avatars qui se chevauchent (« 3 amis y vont »).
class AvatarStack extends StatelessWidget {
  const AvatarStack(this.people, {super.key, this.size = 30});
  final List<Person> people;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + (people.length - 1) * size * 0.62,
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < people.length; i++) Positioned(left: i * size * 0.62, child: Avatar(people[i], size: size, ring: true)),
        ],
      ),
    );
  }
}

/// Petite étiquette (type de lieu, affluence, durée).
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.icon, this.color, this.onPhoto = false});
  final String label;
  final String? icon;
  final Color? color;

  /// Sur une photo : fond translucide et texte blanc.
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    final fg = onPhoto ? Colors.white : (color ?? c.ink);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: onPhoto ? Colors.white.withValues(alpha: 0.2) : (color?.withValues(alpha: 0.12) ?? c.glassFill),
        borderRadius: BorderRadius.circular(12),
        border: onPhoto ? Border.all(color: Colors.white.withValues(alpha: 0.35), width: 0.5) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[WamiIcon(icon!, size: 14, color: fg), const SizedBox(width: 4)],
          Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}

/// Couleur et libellé d'affluence.
Color crowdColor(Crowd c) => switch (c) { Crowd.calm => const Color(0xFF2E9E6A), Crowd.lively => WamiColors.accent, Crowd.busy => const Color(0xFFE0482A) };

/// Titre de section (« Pour vous » · « Tout voir »).
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(child: Text(title, style: WamiText.title2.copyWith(color: c.ink))),
          if (action != null)
            GestureDetector(onTap: onAction, child: Text(action!, style: TextStyle(fontSize: 15, color: c.tint, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

/// Carte arrondie de base.
class WamiCard extends StatelessWidget {
  const WamiCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.onTap, this.radius = 22});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: BorderSide(color: c.line, width: 0.5)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// Ligne d'information avec icône (horaires, prix, adresse).
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.icon, required this.text, this.trailing});
  final String icon;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          WamiIcon(icon, size: 20, color: c.muted),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: WamiText.callout.copyWith(color: c.ink))),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// État vide ou d'erreur : une phrase et, si utile, une action.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.text, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.wami;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, textAlign: TextAlign.center, style: WamiText.callout.copyWith(color: c.muted)),
          if (action != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onAction, child: Text(action!, style: TextStyle(color: c.tint, fontWeight: FontWeight.w600))),
          ],
        ],
      ),
    );
  }
}

/// Indicateur de chargement du système (roue iOS, cercle Material).
class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator.adaptive()));
}
