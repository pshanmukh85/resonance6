import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../theme/app_themes.dart';

/// Full-screen minimal atmospheric background tailored to the selected Resonance world.
class ThemeBackdrop extends StatelessWidget {
  final Widget child;

  const ThemeBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().current;
    return Container(
      decoration: BoxDecoration(
        color: theme.bgBase,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: theme.gradientColors,
          stops: const [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _WorldMotifPainter(theme),
              ),
            ),
          ),
          // Soft readability scrim
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      theme.bgBase.withValues(alpha: 0.25),
                      theme.bgBase.withValues(alpha: 0.45),
                      theme.bgBase.withValues(alpha: 0.78),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _WorldMotifPainter extends CustomPainter {
  final AppThemeData theme;
  _WorldMotifPainter(this.theme);

  @override
  void paint(Canvas canvas, Size size) {
    // Ambient glowing orb
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.75, -0.7),
        radius: 0.9,
        colors: [
          theme.accent.withValues(alpha: 0.24),
          theme.accent2.withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), glowPaint);

    final secondaryGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.85, 0.65),
        radius: 0.85,
        colors: [
          theme.accent2.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), secondaryGlow);

    final stroke = Paint()
      ..color = theme.accent.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    switch (theme.id) {
      case 'spiderman':
        // Minimal top-right corner silk web
        final origin = Offset(size.width, 0);
        for (var i = 0; i <= 5; i++) {
          final angle = math.pi * 0.5 + (math.pi * 0.5) * (i / 5);
          canvas.drawLine(
            origin,
            origin + Offset(math.cos(angle) * 200, math.sin(angle) * 200),
            stroke,
          );
        }
        for (final r in [48.0, 96.0, 148.0, 196.0]) {
          canvas.drawCircle(origin, r, stroke..color = Colors.white.withValues(alpha: 0.09));
        }
        break;
      case 'batman':
        // Subtle diagonal spotlight beam
        final beam = Path()
          ..moveTo(size.width * 0.2, 0)
          ..lineTo(size.width * 0.55, 0)
          ..lineTo(size.width * 0.85, size.height * 0.55)
          ..lineTo(size.width * 0.05, size.height * 0.55)
          ..close();
        canvas.drawPath(
          beam,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                theme.accent.withValues(alpha: 0.14),
                Colors.transparent,
              ],
            ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.6)),
        );
        break;
      case 'dune':
        // Sweeping minimal desert ridge
        final ridge = Path()
          ..moveTo(0, size.height * 0.72)
          ..quadraticBezierTo(size.width * 0.35, size.height * 0.62, size.width * 0.68, size.height * 0.74)
          ..quadraticBezierTo(size.width * 0.88, size.height * 0.8, size.width, size.height * 0.7)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(ridge, Paint()..color = theme.accent.withValues(alpha: 0.10));
        break;
      case 'valorant':
        // Diagonal protocol line + corner ticks
        canvas.drawLine(
          Offset(0, size.height * 0.28),
          Offset(size.width * 0.65, 0),
          stroke..color = theme.accent.withValues(alpha: 0.25),
        );
        canvas.drawLine(
          Offset(size.width * 0.35, size.height),
          Offset(size.width, size.height * 0.68),
          stroke..color = theme.accent2.withValues(alpha: 0.20),
        );
        break;
      case 'doomsday':
        // Quiet emerald aurora wave
        final rift = Path()
          ..moveTo(0, size.height * 0.22)
          ..cubicTo(
            size.width * 0.3,
            size.height * 0.08,
            size.width * 0.65,
            size.height * 0.32,
            size.width,
            size.height * 0.16,
          );
        canvas.drawPath(
          rift,
          Paint()
            ..color = theme.accent.withValues(alpha: 0.22)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        break;
      case 'cyberpunk':
        // Soft vertical rain light streaks
        final rain = Paint()
          ..color = theme.accent2.withValues(alpha: 0.10)
          ..strokeWidth = 1.0;
        for (var i = 0; i < 14; i++) {
          final x = (i + 0.5) * (size.width / 14);
          final yStart = ((i * 53) % 240).toDouble();
          canvas.drawLine(Offset(x, yStart), Offset(x, yStart + 70), rain);
        }
        break;
      case 'ghibli':
        // Soft rolling pine hills
        final hill = Path()
          ..moveTo(0, size.height * 0.78)
          ..quadraticBezierTo(size.width * 0.5, size.height * 0.66, size.width, size.height * 0.76)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(hill, Paint()..color = theme.accent.withValues(alpha: 0.09));
        break;
      default:
        // Prism soft light ray
        canvas.drawLine(
          Offset(0, size.height * 0.12),
          Offset(size.width, size.height * 0.48),
          Paint()
            ..color = theme.accent2.withValues(alpha: 0.12)
            ..strokeWidth = 28.0,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _WorldMotifPainter oldDelegate) =>
      oldDelegate.theme.id != theme.id;
}
