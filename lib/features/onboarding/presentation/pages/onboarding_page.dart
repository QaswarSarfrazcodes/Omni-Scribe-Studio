import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../widgets/onboarding_slide.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  final _slides = const [
    OnboardingSlideData(
      illustration: RecordEverywhereArt(),
      headline: 'Record once, publish\neverywhere',
      body: 'Turn a single video into a blog post, LinkedIn update, '
          'and Twitter thread — automatically.',
    ),
    OnboardingSlideData(
      illustration: OneVideoThreeDraftsArt(),
      headline: 'AI writes your blog,\nLinkedIn & Twitter in one\npass',
      body: 'One video in, three ready-to-post drafts out — in under '
          '15 seconds.',
    ),
    OnboardingSlideData(
      illustration: CoverArtSampleArt(),
      headline: 'Cover art generated\nautomatically',
      body: 'Every post gets a photorealistic, on-brand cover image — '
          'no design skills needed.',
    ),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    if (mounted) context.go('/auth');
  }

  void _next() {
    if (_index < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _slides.length - 1;
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      body: AppAmbientBackground(
        variant: AmbientVariant.mesh,
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 24, top: 4),
                  child: TextButton(
                    onPressed: _finish,
                    child: Text(
                      'Skip',
                      style: AppTextStyles.caption.copyWith(
                        color: FreshMint.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => OnboardingSlide(data: _slides[i]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: isLast
                    ? AppPillButton(
                        label: 'Get Started',
                        icon: Icons.arrow_forward_rounded,
                        style: PillButtonStyle.luxury,
                        height: 56,
                        onPressed: _finish,
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _DotIndicator(count: _slides.length, index: _index),
                          _NextButton(onTap: _next),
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

class _DotIndicator extends StatelessWidget {
  final int count;
  final int index;
  const _DotIndicator({required this.count, required this.index});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(right: 6),
          width: active ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? FreshMint.accentDeep : FreshMint.dotInactive,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _NextButton extends StatelessWidget {
  final VoidCallback onTap;
  const _NextButton({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FreshMint.accentFill,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: [
          BoxShadow(
            color: FreshMint.accentDeep.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Next',
                  style: AppTextStyles.button.copyWith(
                    color: FreshMint.accentDeepDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, size: 18, color: FreshMint.accentDeepDark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
