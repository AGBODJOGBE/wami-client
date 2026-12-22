import 'package:flutter/material.dart';

/// Drapeau du Bénin (vert, jaune, rouge), 22 × 15.
class BeninFlag extends StatelessWidget {
  const BeninFlag({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: const SizedBox(
          width: 22,
          height: 15,
          child: Row(
            children: [
              Expanded(flex: 2, child: ColoredBox(color: Color(0xFF008751))),
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    Expanded(child: ColoredBox(color: Color(0xFFFCD116))),
                    Expanded(child: ColoredBox(color: Color(0xFFE8112D))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
