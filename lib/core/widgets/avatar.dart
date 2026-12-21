import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final seed = name.isEmpty ? 0 : name.codeUnits.fold<int>(0, (a, b) => a + b);
    final color = p.topicColor(seed);
    final letter = name.isEmpty ? '?' : String.fromCharCode(name.runes.first).toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: p.border, width: 1.6),
      ),
      child: Text(
        letter,
        style: TextStyle(
          color: p.onAccent,
          fontWeight: FontWeight.w900,
          fontSize: size * 0.42,
        ),
      ),
    );
  }
}
