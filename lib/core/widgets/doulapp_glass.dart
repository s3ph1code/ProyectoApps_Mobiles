import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Fondo sin interacción: no intercepta gestos ni eventos de ratón.
class DoulappGlassBackground extends StatelessWidget {
  final Widget child;
  const DoulappGlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF8F0FF), Color(0xFFF7E5F4), Color(0xFFEDE4FF)],
            ),
          ),
        ),
      ),
      const Positioned.fill(
        child: IgnorePointer(child: CustomPaint(painter: _GlassWaves())),
      ),
      child,
    ],
  );
}

class _GlassWaves extends CustomPainter {
  const _GlassWaves();
  @override
  void paint(Canvas canvas, Size s) {
    final top = Path()
      ..moveTo(s.width * .53, 0)
      ..quadraticBezierTo(
        s.width * .72,
        s.height * .17,
        s.width,
        s.height * .19,
      )
      ..lineTo(s.width, 0)
      ..close();
    final bottom = Path()
      ..moveTo(0, s.height * .78)
      ..cubicTo(
        s.width * .30,
        s.height * .78,
        s.width * .27,
        s.height,
        s.width * .72,
        s.height,
      )
      ..lineTo(0, s.height)
      ..close();
    for (final path in [top, bottom]) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xAAFDF5FF), Color(0x60BB9BF2)],
          ).createShader(Offset.zero & s),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xCCFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GlassWaves oldDelegate) => false;
}

BoxDecoration glassDecoration({double radius = 26}) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  gradient: const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xEFFFFFFF), Color(0xAAF9EEFF)],
  ),
  border: Border.all(color: const Color(0xEFFFFFFF), width: 1.2),
  boxShadow: const [
    BoxShadow(color: Color(0x166A329B), blurRadius: 22, offset: Offset(0, 8)),
  ],
);

class DoulappGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool blur;
  const DoulappGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 28,
    this.blur = true,
  });
  @override
  Widget build(BuildContext context) {
    final inner = DecoratedBox(
      decoration: glassDecoration(radius: radius).copyWith(boxShadow: const []),
      child: Padding(padding: padding, child: child),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x226B369F),
            blurRadius: 25,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: blur
            ? BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: inner,
              )
            : inner,
      ),
    );
  }
}

/// Degradado para acciones principales, sin alterar acciones secundarias.
ButtonStyle doulappPrimaryButtonStyle() => ButtonStyle(
  backgroundBuilder: (context, states, child) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(999),
      gradient: states.contains(WidgetState.disabled)
          ? null
          : const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF9251D5), Color(0xFF7130B8), Color(0xFF8A42C2)],
            ),
      border: states.contains(WidgetState.disabled)
          ? null
          : Border.all(color: const Color(0x55FFFFFF)),
    ),
    child: child,
  ),
  elevation: const WidgetStatePropertyAll(3),
  shadowColor: const WidgetStatePropertyAll(Color(0x557C32C9)),
);
