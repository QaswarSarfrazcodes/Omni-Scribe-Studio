import 'package:flutter/material.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_theme.dart';

class OnboardingSlideData {
  final Widget illustration;
  final String headline;
  final String body;
  const OnboardingSlideData({
    required this.illustration,
    required this.headline,
    required this.body,
  });
}

class OnboardingSlide extends StatelessWidget {
  final OnboardingSlideData data;
  const OnboardingSlide({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Container(color: FreshMint.bgSurfaceAccent, child: data.illustration),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(data.headline, style: AppTextStyles.display),
          const SizedBox(height: AppSpacing.sm),
          Text(data.body, style: AppTextStyles.body.copyWith(color: FreshMint.textSecondary)),
        ],
      ),
    );
  }
}

/// Slide 1 illustration: photo + floating camera badge (bottom-right)
class RecordEverywhereArt extends StatelessWidget {
  const RecordEverywhereArt({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          AppAssets.girlRecordingVideoOnboarding,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: FreshMint.bgSurfaceAccent,
            child: const Center(
              child: Icon(Icons.photo_camera_front_rounded, size: 64, color: FreshMint.accentDeep),
            ),
          ),
        ),
        Positioned(
          right: 14,
          bottom: 14,
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: FreshMint.shadow,
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.videocam_rounded, color: FreshMint.accentDeep, size: 22),
          ),
        ),
      ],
    );
  }
}

/// Slide 2 illustration: central orb + 3 dotted-line icon chips
class OneVideoThreeDraftsArt extends StatelessWidget {
  const OneVideoThreeDraftsArt({super.key});
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DottedLinksPainter(),
      child: Stack(
        children: [
          const Positioned(
            left: 40,
            top: 40,
            child: _IconChip(imagePath: AppAssets.blogIcon),
          ),
          const Positioned(
            right: 40,
            top: 40,
            child: _IconChip(imagePath: AppAssets.linkedinIcon),
          ),
          const Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: _IconChip(imagePath: AppAssets.advertisementIcon),
            ),
          ),
          Center(
            child: Container(
              width: 78,
              height: 78,
              decoration: const BoxDecoration(
                gradient: FreshMint.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: FreshMint.shadow,
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Image.asset(
                  AppAssets.aiChatbot,
                  width: 48,
                  height: 48,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.auto_awesome_rounded,
                    color: FreshMint.accentDeepDark,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconChip extends StatelessWidget {
  final String imagePath;
  const _IconChip({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: FreshMint.shadow,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: Image.asset(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.description_outlined,
          color: FreshMint.accentDeep,
          size: 20,
        ),
      ),
    );
  }
}

class _DottedLinksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = FreshMint.accentDeep.withValues(alpha: 0.35)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final center = Offset(size.width / 2, size.height / 2);
    _dashedLine(canvas, paint, center, Offset(size.width * 0.22, size.height * 0.22));
    _dashedLine(canvas, paint, center, Offset(size.width * 0.78, size.height * 0.22));
    _dashedLine(canvas, paint, center, Offset(size.width * 0.5, size.height * 0.82));
  }

  void _dashedLine(Canvas canvas, Paint paint, Offset a, Offset b) {
    const dashWidth = 4.0, gap = 4.0;
    final dist = (b - a).distance;
    final dir = (b - a) / dist;
    var current = 0.0;
    while (current < dist) {
      final start = a + dir * current;
      final end = a + dir * (current + dashWidth).clamp(0, dist);
      canvas.drawLine(start, end, paint);
      current += dashWidth + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Slide 3 illustration: framed photo sample on the mint panel
class CoverArtSampleArt extends StatelessWidget {
  const CoverArtSampleArt({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: FreshMint.shadow,
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/images/onboarding_cover_sample.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 160,
                color: FreshMint.bgSurfaceWarm,
                child: const Center(
                  child: Icon(Icons.auto_awesome_rounded, size: 48, color: FreshMint.accentDeep),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
