import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../utils/color_x.dart';

/// Yumuşak, renkli "blob" lekeleriyle canlı bir arka plan.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: p.bg)),
        Positioned(top: -90, right: -70, child: _Blob(p.accent, 260, p.blobOpacity)),
        Positioned(top: 320, left: -120, child: _Blob(p.accent2, 280, p.blobOpacity)),
        Positioned(bottom: -60, right: -90, child: _Blob(p.accent3, 240, p.blobOpacity)),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob(this.color, this.size, this.opacity);

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.o(opacity), color.o(0)],
          ),
        ),
      ),
    );
  }
}
