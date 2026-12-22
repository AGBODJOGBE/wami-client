import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Fait arriver des éléments l'un après l'autre (montée de 14 px + fondu),
/// une seule fois à l'ouverture de l'écran. Rien ne bouge si le téléphone
/// demande de réduire les animations.
class StaggerIn extends StatefulWidget {
  const StaggerIn({super.key, required this.children, this.delay = Duration.zero, this.gap = const Duration(milliseconds: 70), this.spacing = 0, this.crossAxisAlignment = CrossAxisAlignment.stretch});

  final List<Widget> children;
  final Duration delay;
  final Duration gap;
  final double spacing;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  State<StaggerIn> createState() => _StaggerInState();
}

class _StaggerInState extends State<StaggerIn> with SingleTickerProviderStateMixin {
  static const _each = Duration(milliseconds: 550);
  late final AnimationController _ctrl;
  bool _started = false;

  Duration get _total => widget.delay + widget.gap * (widget.children.length - 1) + _each;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: _total);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.reduceMotion) {
      _ctrl.value = 1;
    } else {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _total.inMicroseconds.toDouble();
    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.children.length; i++) ...[
          if (i > 0 && widget.spacing > 0) SizedBox(height: widget.spacing),
          _item(i, total),
        ],
      ],
    );
  }

  Widget _item(int i, double total) {
    final start = (widget.delay + widget.gap * i).inMicroseconds / total;
    final end = ((widget.delay + widget.gap * i + _each).inMicroseconds / total).clamp(0.0, 1.0);
    final anim = CurvedAnimation(parent: _ctrl, curve: Interval(start, end, curve: Curves.easeOutCubic));
    return AnimatedBuilder(
      animation: anim,
      builder: (context, child) => Opacity(
        opacity: anim.value,
        child: Transform.translate(offset: Offset(0, 14 * (1 - anim.value)), child: child),
      ),
      child: widget.children[i],
    );
  }
}
