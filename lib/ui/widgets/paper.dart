import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/passbook_theme.dart';

/// Security-paper ground: a faint guilloché weave behind the content.
class Paper extends StatelessWidget {
  const Paper({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    // Material, not ColoredBox: ink splashes of rows and tiles paint on it.
    return Material(
      color: pb.paper,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _Guilloche(pb.weave)),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Guilloche extends CustomPainter {
  _Guilloche(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = .5;
    // Banknote line work: two crossing families of fine phase-modulated
    // waves. Their interference makes the moiré, not any single line.
    for (var family = 0; family < 2; family++) {
      final dir = family == 0 ? 1.0 : -1.0;
      for (var y0 = -40.0; y0 < size.height + 40; y0 += 4) {
        final path = Path();
        for (var x = 0.0; x <= size.width; x += 6) {
          final phase = 2.2 * math.sin(y0 / 53 + family * 1.7);
          final dy = 5 * math.sin(dir * x / 38 + phase) +
              2 * math.sin(x / 11 + y0 / 31);
          x == 0 ? path.moveTo(x, y0 + dy) : path.lineTo(x, y0 + dy);
        }
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Guilloche old) => old.color != color;
}

/// A rotated rubber-stamp impression in teller ink.
class Stamp extends StatelessWidget {
  const Stamp(this.label,
      {super.key, this.color, this.angle = -.14, this.size = 10.5});

  final String label;
  final Color? color;
  final double angle;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Pb.of(context).stamp;
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: c.withValues(alpha: .85), width: 1.8),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(label,
            style: archivo(size, FontWeight.w800,
                color: c.withValues(alpha: .9), spacing: 1.4)),
      ),
    );
  }
}

/// A player's token: filled when decoded (active), outlined when quiet.
class TokenDot extends StatelessWidget {
  const TokenDot(this.colorIndex,
      {super.key, this.active = false, this.size = 12});
  final int colorIndex;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = tokenColor(colorIndex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? c : Colors.transparent,
        border: Border.all(color: c, width: 2),
      ),
    );
  }
}

/// A colour-group swatch; always shown next to the group's name.
class GroupSwatch extends StatelessWidget {
  const GroupSwatch(this.color, {super.key, this.size = 14});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: Pb.of(context).ink.withValues(alpha: .25)),
        ),
      );
}

/// Outlined pill for compact facts (deed count, ANAF risk, jail).
class Fact extends StatelessWidget {
  const Fact(this.text, {super.key, this.color, this.icon});
  final String text;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    final c = color ?? pb.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: color ?? pb.rule, width: 1.4),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: c),
          const SizedBox(width: 5)
        ],
        Flexible(
            child: Text(text, style: archivo(13, FontWeight.w600, color: c))),
      ]),
    );
  }
}

/// Small uppercase section label with a cover-green rule beneath.
class SectionRule extends StatelessWidget {
  const SectionRule(this.label, {super.key, this.trailing});
  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    return Container(
      padding: const EdgeInsets.only(bottom: 6, top: 6),
      decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(
                  color: Theme.of(context).colorScheme.primary, width: 2))),
      child: Row(children: [
        Expanded(child: Text(label.toUpperCase(), style: caps(pb.inkMuted))),
        if (trailing != null) trailing!,
      ]),
    );
  }
}
