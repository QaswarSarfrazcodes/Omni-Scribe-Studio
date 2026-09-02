import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

enum AmbientVariant {
  /// Fluid organic dual-curve ambient aura (inspired by YouTube Premium paywall in Fresh Mint)
  mesh,

  /// Luminous top bloom for headers, auth, and dashboard
  glowTop,

  /// Centered radial multi-ring bloom for splash, AI processing
  orb,

  /// Lightweight subtle ambient aura for content-heavy lists
  subtle,
}

/// A high-performance organic ambient background widget with soft multi-stop lighting
class AppAmbientBackground extends StatelessWidget {
  final Widget child;
  final AmbientVariant variant;
  final bool animate;

  const AppAmbientBackground({
    super.key,
    required this.child,
    this.variant = AmbientVariant.mesh,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Base canvas & ambient mesh custom paint
        RepaintBoundary(
          child: CustomPaint(
            painter: _AmbientMeshPainter(variant: variant),
            size: Size.infinite,
          ),
        ),
        // Foreground content
        child,
      ],
    );
  }
}

class _AmbientMeshPainter extends CustomPainter {
  final AmbientVariant variant;

  const _AmbientMeshPainter({required this.variant});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Base Ice Mint background
    final basePaint = Paint()..color = FreshMint.bgPrimary;
    canvas.drawRect(rect, basePaint);

    if (variant == AmbientVariant.orb) {
      _paintOrbAura(canvas, size);
      return;
    }

    if (variant == AmbientVariant.glowTop) {
      _paintTopGlowAura(canvas, size);
      return;
    }

    if (variant == AmbientVariant.subtle) {
      _paintSubtleAura(canvas, size);
      return;
    }

    // Default: AmbientVariant.mesh (Fluid organic dual-curved wave)
    _paintFluidMeshAura(canvas, size);
  }

  void _paintFluidMeshAura(Canvas canvas, Size size) {
    // Top-left cool mint/cyan luminous glow
    final topGlowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.8, -0.9),
        radius: 0.85,
        colors: [
          const Color(0xFFD3FAE8),
          FreshMint.bgPrimary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.6));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height * 0.6), topGlowPaint);

    // Center-right soft peach/warm-mint glow aura
    final warmOrbPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.9, 0.1),
        radius: 0.75,
        colors: [
          const Color(0xFFFFE8D6).withValues(alpha: 0.40),
          const Color(0xFFDFF7EA).withValues(alpha: 0.25),
          FreshMint.bgPrimary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(size.width * 0.3, 0, size.width * 0.7, size.height * 0.7));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), warmOrbPaint);

    // Organic sweeping bottom curve (The signature YouTube Premium organic wave)
    final path = Path()
      ..moveTo(0, size.height * 0.62)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.68,
        size.width * 0.65,
        size.height * 0.48,
        size.width,
        size.height * 0.32,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final wavePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          const Color(0xFFFFE2CE).withValues(alpha: 0.65), // soft ambient peach
          const Color(0xFFC8F7DF).withValues(alpha: 0.50), // fresh mint bridge
          const Color(0xFFB7F3D0).withValues(alpha: 0.20),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, size.height * 0.3, size.width, size.height * 0.7));

    canvas.drawPath(path, wavePaint);

    // Secondary subtle wave overlay for soft depth
    final secondaryPath = Path()
      ..moveTo(0, size.height * 0.76)
      ..cubicTo(
        size.width * 0.45,
        size.height * 0.82,
        size.width * 0.75,
        size.height * 0.65,
        size.width,
        size.height * 0.55,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final secondaryPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFFFFD5BD).withValues(alpha: 0.45),
          const Color(0xFFDFF7EA).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, size.height * 0.5, size.width, size.height * 0.5));

    canvas.drawPath(secondaryPath, secondaryPaint);
  }

  void _paintTopGlowAura(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -1.0),
        radius: 0.9,
        colors: [
          FreshMint.accentFill.withValues(alpha: 0.35),
          const Color(0xFFFFE8D6).withValues(alpha: 0.20),
          FreshMint.bgPrimary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.6));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height * 0.6), glowPaint);
  }

  void _paintOrbAura(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);
    final radius = math.min(size.width, size.height) * 0.65;

    final orbPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          FreshMint.accentFill.withValues(alpha: 0.60),
          const Color(0xFFFFE8D6).withValues(alpha: 0.30),
          FreshMint.bgPrimary.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, orbPaint);
  }

  void _paintSubtleAura(Canvas canvas, Size size) {
    final subtlePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.8, -0.6),
        radius: 1.0,
        colors: [
          FreshMint.accentFill.withValues(alpha: 0.25),
          FreshMint.bgPrimary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), subtlePaint);
  }

  @override
  bool shouldRepaint(covariant _AmbientMeshPainter oldDelegate) =>
      oldDelegate.variant != variant;
}
