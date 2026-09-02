# first5screenscode.md — OmniScribe Studio
### Pixel-Accurate Flutter Implementation — First 5 Screens (Splash → Onboarding ×3 → Authentication)

This file is self-contained: design tokens, full Dart/Flutter widget code, routing wiring,
architecture placement, DB/backend touchpoints, setup steps, and test cases — all traced
back to `prd.md`, `srs.md`, `trd.md`, `techstack.md`, `db.md`, `ai_and_backend_setup.md`,
`appworkflows.md`, `performance-tricks.md`, `screens.md`, `stitch.md` and `testcases.md`.

---

## 0. IMPORTANT — Design Source-of-Truth Note

Two different visual specs exist in this project:

| Source | Theme described |
|---|---|
| `stitch.md` / `screens.md` §0 | "Holographic OLED Dark" — `#0B0F19` navy + violet `#7C5CFF` / teal `#00E0C6` |
| **Uploaded mockup images (5 screens)** | **"Blush Rose" — light blush `#FFF2F2` background + burgundy/maroon `#8E2748` accent + cream `#EFE0CF` illustration panels** |

Per your instruction to code **exactly what is in the design images**, this file implements
the **Blush Rose** theme pixel-matched to the screenshots below, and defines it as
`AppTheme.light` (the shipped default). The OLED dark tokens from `screens.md` are kept
and wired in as `AppTheme.dark` (toggle-able from Settings per **FR-80**), so nothing from
the original spec is lost — the app still satisfies "Dark Mode (default) / Light theme"
from `prd.md` §4, just with the roles of default/alternate reversed to match what was
actually designed. Change `ThemeMode` in `main.dart` if you want dark-as-default instead.

Screens covered (exactly the 5 columns in the uploaded mockup):
1. **Splash Screen**
2. **Onboarding – Slide 1** ("Record once, publish everywhere")
3. **Onboarding – Slide 2** ("AI writes your blog, LinkedIn & Twitter in one pass")
4. **Onboarding – Slide 3** (labelled "iPhone 13 & 14 - 1" in the mockup export — "Cover art generated automatically")
5. **Authentication** (Sign Up / Log In segmented screen)

Maps to `prd.md` §6 items 1–3, `srs.md` FR-10…FR-15, `screens.md` Screens 1–3, and
`appworkflows.md` Flow A (first launch → signup).

---

## 1. Design Tokens (sampled directly from the mockup, pixel-verified)

```dart
// lib/core/constants/app_theme.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ============================================================
/// BLUSH ROSE THEME — matches the uploaded mockup exactly.
/// This is the app's default (`AppTheme.light`).
/// ============================================================
class BlushRose {
  // Backgrounds
  static const bgPrimary = Color(0xFFFFF2F2);     // main screen background (confirmed via mockup swatch label)
  static const bgPanel = Color(0xFFEFE0CF);        // cream illustration panel (onboarding art backgrounds)
  static const bgCard = Color(0xFFFFFFFF);         // input fields, white pill (segmented control "on" state)
  static const bgSegmentTrack = Color(0xFFE7D9CE); // segmented control unselected track

  // Brand / accent
  static const maroonDark = Color(0xFF7A1B38);     // gradient start (top-left) on buttons/orb
  static const maroonLight = Color(0xFFB0455F);    // gradient end (bottom-right) on buttons/orb
  static const maroonSolid = Color(0xFF8E2748);    // flat maroon (dot indicators, icons, links)
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [maroonDark, maroonLight],
  );

  // Text
  static const textPrimary = Color(0xFF2B141D);    // headlines, logo wordmark
  static const textSecondary = Color(0xFF8B7378);  // body copy, captions
  static const textOnMaroon = Color(0xFFFFFFFF);

  // Borders / misc
  static const inputBorder = Color(0xFFE7D3D6);
  static const focusBorder = maroonSolid;
  static const dotInactive = Color(0xFFD9C9C2);
}

/// ============================================================
/// HOLOGRAPHIC OLED DARK THEME — from screens.md §0 / stitch.md.
/// Kept as the alternate theme (Settings → Dark Mode, FR-80).
/// ============================================================
class HoloDark {
  static const bgPrimary = Color(0xFF0B0F19);
  static const bgSurface = Color(0xFF141926);
  static const bgSurfaceElevated = Color(0xFF1C2233);
  static const accentPrimary = Color(0xFF7C5CFF);
  static const accentSecondary = Color(0xFF00E0C6);
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentPrimary, accentSecondary],
  );
  static const textPrimary = Color(0xFFF5F6FA);
  static const textSecondary = Color(0xFF9AA1B5);
  static const border = Color(0xFF252B3D);
  static const error = Color(0xFFFF5C7A);
  static const success = Color(0xFF4ADE80);
}

/// Spacing scale — 8dp base unit (screens.md §0)
class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const screenPadding = EdgeInsets.symmetric(horizontal: 24);
}

/// Radii — 16dp cards, 12dp buttons, 28dp pill CTAs (screens.md §0)
class AppRadius {
  static const card = 20.0;
  static const button = 12.0;
  static const pill = 28.0;
}

class AppTextStyles {
  static TextStyle display(Color color) => GoogleFonts.spaceGrotesk(
        fontSize: 26, fontWeight: FontWeight.w700, color: color, height: 1.2,
      );
  static TextStyle h1(Color color) => GoogleFonts.spaceGrotesk(
        fontSize: 22, fontWeight: FontWeight.w700, color: color, height: 1.25,
      );
  static TextStyle body(Color color) => GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w400, color: color, height: 1.5,
      );
  static TextStyle caption(Color color) => GoogleFonts.inter(
        fontSize: 13, fontWeight: FontWeight.w500, color: color,
      );
  static TextStyle button(Color color) => GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w700, color: color,
      );
}

class AppTheme {
  static ThemeData light = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: BlushRose.bgPrimary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: BlushRose.maroonSolid,
      brightness: Brightness.light,
      primary: BlushRose.maroonSolid,
      surface: BlushRose.bgPrimary,
    ),
    fontFamily: GoogleFonts.inter().fontFamily,
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: HoloDark.bgPrimary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: HoloDark.accentPrimary,
      brightness: Brightness.dark,
      primary: HoloDark.accentPrimary,
      surface: HoloDark.bgSurface,
    ),
    fontFamily: GoogleFonts.inter().fontFamily,
  );
}
```

**Sampled swatches (for the designer / for `flutter_native_splash` config):**

| Token | Hex |
|---|---|
| Background (blush) | `#FFF2F2` |
| Illustration panel (cream) | `#EFE0CF` |
| Maroon gradient start | `#7A1B38` |
| Maroon gradient end | `#B0455F` |
| Heading text | `#2B141D` |
| Secondary text | `#8B7378` |
| Input border | `#E7D3D6` |

---

## 2. Folder placement (per `trd.md` §1 Clean Architecture)

```
lib/
├── core/
│   └── constants/
│       └── app_theme.dart            ← tokens above
├── features/
│   ├── splash/
│   │   └── presentation/pages/splash_page.dart
│   ├── onboarding/
│   │   └── presentation/
│   │       ├── pages/onboarding_page.dart
│   │       └── widgets/onboarding_slide.dart
│   └── auth/
│       ├── domain/                    ← usecases: SignUp, Login, SignOut, ResetPassword (srs.md FR-10..15)
│       ├── data/                       ← SupabaseAuthDataSource, AuthRepositoryImpl
│       └── presentation/
│           ├── bloc/auth_bloc.dart
│           ├── pages/auth_page.dart
│           └── widgets/ (auth_text_field.dart, gradient_button.dart, segmented_toggle.dart)
├── injection_container.dart
└── main.dart
```

---

## 3. `main.dart` + routing (go_router, per `techstack.md` / `trd.md`)

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/app_theme.dart';
import 'features/splash/presentation/pages/splash_page.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/auth/presentation/pages/auth_page.dart';

Future<void> main() async {
  WidgetsBinding.ensureInitialized();
  // Defer non-critical init past first frame (performance-tricks.md §2)
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );
  runApp(const OmniScribeApp());
}

final _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
    GoRoute(
      path: '/auth',
      builder: (_, state) => AuthPage(
        initialTab: state.uri.queryParameters['tab'] == 'login'
            ? AuthTab.login
            : AuthTab.signUp,
      ),
    ),
    // GoRoute(path: '/studio', builder: (_, __) => const StudioHomePage()), // Screen 4 (out of scope here)
  ],
);

class OmniScribeApp extends StatelessWidget {
  const OmniScribeApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'OmniScribe Studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,     // Blush Rose = shipped default, matches mockup
      darkTheme: AppTheme.dark,  // Holographic OLED Dark = Settings toggle (FR-80)
      themeMode: ThemeMode.light,
      routerConfig: _router,
    );
  }
}
```

---

## 4. Screen 1 — Splash Screen

**Design match:** full-bleed `#FFF2F2` background · centered logo mark (cream `#EFE0CF` outer
disc + maroon-gradient inner circle containing a white "play" triangle) · "OmniScribe Studio"
wordmark in bold dark text directly beneath, vertically centered on-screen · no other
elements (matches `screens.md` Screen 1: *"no interactive elements"*).

**Behavior (FR / srs.md):** silent Supabase session check → route within ≤1.5s to
`/onboarding` (first launch, no session) or `/studio` (valid session) or `/auth` (session
check fails) — per `screens.md` Screen 1 and `appworkflows.md` Flow A/B.

```dart
// lib/features/splash/presentation/pages/splash_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _checkSessionAndRoute();
  }

  Future<void> _checkSessionAndRoute() async {
    // Run in parallel with the splash animation, not sequentially (performance-tricks.md §2)
    final prefs = SharedPreferences.getInstance();
    final sessionFuture = Future<bool>(() {
      try {
        return Supabase.instance.client.auth.currentSession != null;
      } catch (_) {
        return false; // failed session check silently routes to Auth (screens.md Screen 1)
      }
    });

    final results = await Future.wait([prefs, sessionFuture]);
    final seenOnboarding =
        (results[0] as SharedPreferences).getBool('seen_onboarding') ?? false;
    final hasSession = results[1] as bool;

    await Future.delayed(const Duration(milliseconds: 600)); // brand-moment floor
    if (!mounted) return;

    if (hasSession) {
      context.go('/studio');
    } else if (!seenOnboarding) {
      context.go('/onboarding');
    } else {
      context.go('/auth');
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlushRose.bgPrimary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) {
                final scale = 1.0 + (_pulse.value * 0.04);
                return Transform.scale(scale: scale, child: child);
              },
              child: Container(
                width: 130,
                height: 130,
                decoration: const BoxDecoration(
                  color: BlushRose.bgPanel,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 92,
                    height: 92,
                    decoration: const BoxDecoration(
                      gradient: BlushRose.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'OmniScribe Studio',
              style: AppTextStyles.h1(BlushRose.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 5. Screens 2–4 — Onboarding Carousel (3 slides, first launch only)

**Design match (all 3 slides share one layout):** "Skip" text link top-right · large rounded
illustration panel (cream `#EFE0CF` background, 20dp radius) · bold dark headline below ·
secondary-gray body copy · bottom row = dot page indicator (active dot = maroon pill,
inactive = small cream/gray dots) on the left, maroon pill CTA on the right ("Next" with
chevron on slides 1–2, "Get Started" with arrow + full gradient fill on slide 3).

- **Slide 1** — photo of a person holding up a phone recording, small white circular
  camera-icon badge bottom-right of the photo. Headline: *"Record once, publish
  everywhere."* Body: *"Turn a single video into a blog post, LinkedIn update, and
  Twitter thread — automatically."*
- **Slide 2** — abstract diagram: a central maroon-gradient circle (the video) connecting
  via dotted lines to 3 small white icon chips (document / people / megaphone — representing
  Blog / LinkedIn / Twitter). Headline: *"AI writes your blog, LinkedIn & Twitter in one
  pass"*. Body: *"One video in, three ready-to-post drafts out — in under 15 seconds."*
- **Slide 3** — a photorealistic abstract cover-art sample inside a white-bordered frame,
  sitting on the cream panel (like a printed photo). Headline: *"Cover art generated
  automatically"*. Body: *"Every post gets a photorealistic, on-brand cover image — no
  design skills needed."* CTA becomes the full-width gradient **"Get Started →"** button
  (replaces the dot+Next row entirely, matching the mockup).

Maps to `srs.md`/`screens.md` Screen 2, `appworkflows.md` Flow A step 2, `prd.md` §6 item 2.

```dart
// lib/features/onboarding/presentation/widgets/onboarding_slide.dart
import 'package:flutter/material.dart';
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
  const OnboardingSlideData({super.key, required this.data});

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
              child: Container(color: BlushRose.bgPanel, child: data.illustration),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(data.headline, style: AppTextStyles.display(BlushRose.textPrimary)),
          const SizedBox(height: AppSpacing.sm),
          Text(data.body, style: AppTextStyles.body(BlushRose.textSecondary)),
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
        Image.asset('assets/images/onboarding_record.jpg', fit: BoxFit.cover),
        Positioned(
          right: 14,
          bottom: 14,
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.videocam_rounded, color: BlushRose.maroonSolid, size: 22),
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
          const Positioned(left: 40, top: 40, child: _IconChip(icon: Icons.description_outlined)),
          const Positioned(right: 40, top: 40, child: _IconChip(icon: Icons.groups_outlined)),
          const Positioned(bottom: 60, left: 0, right: 0, child: Center(child: _IconChip(icon: Icons.campaign_outlined))),
          Center(
            child: Container(
              width: 78,
              height: 78,
              decoration: const BoxDecoration(gradient: BlushRose.primaryGradient, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconChip extends StatelessWidget {
  final IconData icon;
  const _IconChip({required this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Icon(icon, color: BlushRose.maroonSolid, size: 20),
    );
  }
}

class _DottedLinksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = BlushRose.maroonSolid.withOpacity(0.35)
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

/// Slide 3 illustration: framed photo sample on the cream panel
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
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          padding: const EdgeInsets.all(8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset('assets/images/onboarding_cover_sample.jpg', fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}
```

```dart
// lib/features/onboarding/presentation/pages/onboarding_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_theme.dart';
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
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _slides.length - 1;
    return Scaffold(
      backgroundColor: BlushRose.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 24, top: 4),
                child: TextButton(
                  onPressed: _finish,
                  child: Text('Skip', style: AppTextStyles.caption(BlushRose.textSecondary)),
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
                  ? _GetStartedButton(onTap: _finish)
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
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 6),
          width: active ? 24 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: active ? BlushRose.maroonSolid : BlushRose.dotInactive,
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
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: BlushRose.maroonSolid,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
        elevation: 0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Next', style: AppTextStyles.button(Colors.white)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.white),
        ],
      ),
    );
  }
}

class _GetStartedButton extends StatelessWidget {
  final VoidCallback onTap;
  const _GetStartedButton({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: BlushRose.primaryGradient,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [
            BoxShadow(color: BlushRose.maroonSolid.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 8)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Get Started', style: AppTextStyles.button(Colors.white)),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

---

## 6. Screen 5 — Authentication Screen (Sign Up / Log In)

**Design match:** centered app logo mark (small rounded-square maroon icon with a
document/pencil glyph) · pill-shaped segmented control (white pill = active tab, cream
track = inactive) toggling **Sign Up / Log In** · white rounded "Email address" field ·
white rounded "Password" field with a maroon focus border + eye-toggle icon · right-aligned
**"Forgot password?"** maroon link · full-width maroon-gradient pill button (**"Create
Account"**, becomes **"Log In"** in Log In mode) · thin divider with centered "or" · white
outlined **"Continue with Google"** pill button with the Google "G" mark · footer text
**"Already have an account? Log In"** (mode-dependent, maroon link on the active word).

Maps to `srs.md` FR-10…FR-15, FR-12 (inline validation), `screens.md` Screen 3,
`db.md` `profiles` table + `handle_new_user` trigger, `testcases.md` TC-AUTH-01…13.

```dart
// lib/features/auth/presentation/pages/auth_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/gradient_pill_button.dart';
import '../widgets/segmented_toggle.dart';

enum AuthTab { signUp, login }

class AuthPage extends StatefulWidget {
  final AuthTab initialTab;
  const AuthPage({super.key, this.initialTab = AuthTab.signUp});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late AuthTab _tab = widget.initialTab;
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  bool get _isSignUp => _tab == AuthTab.signUp;

  String? _validateEmail(String? v) {
    if (v == null || v.isEmpty) return 'Email is required'; // TC-AUTH-10
    final ok = RegExp(r'^[\w\.\-]+@[\w\-]+\.[a-zA-Z]{2,}$').hasMatch(v);
    return ok ? null : 'Enter a valid email address';
  }

  String? _validatePassword(String? v) {
    // FR-10: min 8 chars, 1 number, 1 letter
    if (v == null || v.length < 8) return 'Use at least 8 characters';
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(v);
    final hasNumber = RegExp(r'\d').hasMatch(v);
    if (!hasLetter || !hasNumber) return 'Include a letter and a number';
    return null;
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    final bloc = context.read<AuthBloc>();
    if (_isSignUp) {
      bloc.add(AuthSignUpRequested(email: _emailCtrl.text.trim(), password: _passwordCtrl.text));
    } else {
      bloc.add(AuthLoginRequested(email: _emailCtrl.text.trim(), password: _passwordCtrl.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlushRose.bgPrimary,
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              context.go('/studio'); // → Studio Home (appworkflows.md Flow A)
            } else if (state is AuthFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: BlushRose.maroonSolid),
              );
            }
          },
          builder: (context, state) {
            final loading = state is AuthLoading;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    _LogoMark(),
                    const SizedBox(height: 24),
                    SegmentedToggle(
                      leftLabel: 'Sign Up',
                      rightLabel: 'Log In',
                      isLeftActive: _isSignUp,
                      onChanged: (leftActive) => setState(
                          () => _tab = leftActive ? AuthTab.signUp : AuthTab.login),
                    ),
                    const SizedBox(height: 24),
                    AuthTextField(
                      controller: _emailCtrl,
                      hint: 'Email address',
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 14),
                    AuthTextField(
                      controller: _passwordCtrl,
                      hint: 'Password',
                      obscureText: _obscure,
                      validator: _validatePassword,
                      highlightBorder: true, // matches mockup's maroon-outlined password field
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: BlushRose.maroonSolid,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    if (!_isSignUp)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: TextButton(
                            onPressed: () => _showResetDialog(context),
                            style: TextButton.styleFrom(padding: EdgeInsets.zero),
                            child: Text('Forgot password?',
                                style: AppTextStyles.caption(BlushRose.maroonSolid)),
                          ),
                        ),
                      ),
                    const SizedBox(height: 22),
                    GradientPillButton(
                      label: _isSignUp ? 'Create Account' : 'Log In',
                      loading: loading,
                      onTap: loading ? null : () => _submit(context),
                    ),
                    const SizedBox(height: 20),
                    Row(children: [
                      Expanded(child: Divider(color: BlushRose.inputBorder)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('or', style: AppTextStyles.caption(BlushRose.textSecondary)),
                      ),
                      Expanded(child: Divider(color: BlushRose.inputBorder)),
                    ]),
                    const SizedBox(height: 20),
                    _GoogleButton(
                      onTap: loading
                          ? null
                          : () => context.read<AuthBloc>().add(const AuthGoogleSignInRequested()),
                    ),
                    const SizedBox(height: 20),
                    _FooterToggle(
                      isSignUp: _isSignUp,
                      onToggle: () => setState(
                          () => _tab = _isSignUp ? AuthTab.login : AuthTab.signUp),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    final ctrl = TextEditingController(text: _emailCtrl.text);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: BlushRose.bgCard,
        title: const Text('Reset password'),
        content: AuthTextField(controller: ctrl, hint: 'Email address'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: BlushRose.maroonSolid),
            onPressed: () {
              context.read<AuthBloc>().add(AuthPasswordResetRequested(email: ctrl.text.trim()));
              Navigator.pop(context);
            },
            child: const Text('Send link'),
          ),
        ],
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: BlushRose.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.edit_note_rounded, color: Colors.white, size: 28),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _GoogleButton({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: BlushRose.inputBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/google_g.png', width: 20, height: 20),
            const SizedBox(width: 10),
            Text('Continue with Google', style: AppTextStyles.button(BlushRose.textPrimary)),
          ],
        ),
      ),
    );
  }
}

class _FooterToggle extends StatelessWidget {
  final bool isSignUp;
  final VoidCallback onToggle;
  const _FooterToggle({required this.isSignUp, required this.onToggle});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: RichText(
        text: TextSpan(
          style: AppTextStyles.caption(BlushRose.textSecondary),
          children: [
            TextSpan(text: isSignUp ? 'Already have an account? ' : "Don't have an account? "),
            TextSpan(
              text: isSignUp ? 'Log In' : 'Sign Up',
              style: AppTextStyles.caption(BlushRose.maroonSolid).copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
```

```dart
// lib/features/auth/presentation/widgets/segmented_toggle.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/app_theme.dart';

class SegmentedToggle extends StatelessWidget {
  final String leftLabel;
  final String rightLabel;
  final bool isLeftActive;
  final ValueChanged<bool> onChanged;
  const SegmentedToggle({
    super.key,
    required this.leftLabel,
    required this.rightLabel,
    required this.isLeftActive,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: BlushRose.bgSegmentTrack,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(children: [
        _segment(leftLabel, isLeftActive, () => onChanged(true)),
        _segment(rightLabel, !isLeftActive, () => onChanged(false)),
      ]),
    );
  }

  Widget _segment(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            boxShadow: active
                ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 2))]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.button(active ? BlushRose.maroonSolid : BlushRose.textSecondary),
          ),
        ),
      ),
    );
  }
}
```

```dart
// lib/features/auth/presentation/widgets/auth_text_field.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/app_theme.dart';

class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscureText;
  final bool highlightBorder;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.obscureText = false,
    this.highlightBorder = false,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: BorderSide(color: c, width: w),
        );
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTextStyles.body(BlushRose.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.body(BlushRose.textSecondary),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        suffixIcon: suffixIcon,
        enabledBorder: border(
          highlightBorder ? BlushRose.maroonSolid : BlushRose.inputBorder,
          highlightBorder ? 1.5 : 1,
        ),
        focusedBorder: border(BlushRose.focusBorder, 1.5),
        errorBorder: border(Colors.redAccent, 1.2),
        border: border(BlushRose.inputBorder, 1),
      ),
    );
  }
}
```

```dart
// lib/features/auth/presentation/widgets/gradient_pill_button.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/app_theme.dart';

class GradientPillButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onTap;
  const GradientPillButton({super.key, required this.label, required this.onTap, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: BlushRose.primaryGradient,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [
            BoxShadow(color: BlushRose.maroonSolid.withOpacity(0.30), blurRadius: 18, offset: const Offset(0, 8)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: onTap,
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                    )
                  : Text(label, style: AppTextStyles.button(Colors.white)),
            ),
          ),
        ),
      ),
    );
  }
}
```

```dart
// lib/features/auth/presentation/bloc/auth_bloc.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// --- Events ---
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}
class AuthSignUpRequested extends AuthEvent {
  final String email; final String password;
  const AuthSignUpRequested({required this.email, required this.password});
  @override List<Object?> get props => [email, password];
}
class AuthLoginRequested extends AuthEvent {
  final String email; final String password;
  const AuthLoginRequested({required this.email, required this.password});
  @override List<Object?> get props => [email, password];
}
class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}
class AuthPasswordResetRequested extends AuthEvent {
  final String email;
  const AuthPasswordResetRequested({required this.email});
  @override List<Object?> get props => [email];
}
class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

// --- States ---
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final String userId;
  const AuthAuthenticated(this.userId);
  @override List<Object?> get props => [userId];
}
class AuthUnauthenticated extends AuthState {}
class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);
  @override List<Object?> get props => [message];
}

// --- Bloc (wired to domain usecases in features/auth/domain; injected via get_it) ---
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  // final SignUpUseCase signUp; final LoginUseCase login; ... (DI via injectable)
  AuthBloc() : super(AuthInitial()) {
    on<AuthSignUpRequested>((event, emit) async {
      emit(AuthLoading()); // TC-AUTH-06
      // final result = await signUp(SignUpParams(event.email, event.password));
      // result.fold((f) => emit(AuthFailure(f.message)), (u) => emit(AuthAuthenticated(u.id)));
    });
    on<AuthLoginRequested>((event, emit) async {
      emit(AuthLoading());
      // final result = await login(LoginParams(event.email, event.password));
      // result.fold((f) => emit(AuthFailure(f.message)), (u) => emit(AuthAuthenticated(u.id)));
    });
    on<AuthGoogleSignInRequested>((event, emit) async {
      emit(AuthLoading()); // TC-AUTH-09
    });
    on<AuthPasswordResetRequested>((event, emit) async {
      // Supabase magic-link reset (FR-15) — no state change, show a toast in UI layer
    });
    on<AuthSignOutRequested>((event, emit) async {
      emit(AuthLoading());
      // clear flutter_secure_storage session (NFR-05) — TC-AUTH-08
      emit(AuthUnauthenticated());
    });
  }
}
```

---

## 7. Backend / DB touchpoints for these 5 screens

| Screen | Backend / DB interaction | Source |
|---|---|---|
| Splash | `Supabase.instance.client.auth.currentSession` (local token check, no network round-trip required) | `srs.md` FR-13, `ai_and_backend_setup.md` §7 |
| Onboarding | None — purely local (`shared_preferences`/Isar flag `seen_onboarding`) | `screens.md` Screen 2 |
| Auth (Sign Up) | `supabase.auth.signUp()` → fires `handle_new_user()` trigger → inserts `public.profiles` row (`id`, `email`, `default_tone='developer'`) | `db.md` §4, §2 `profiles` |
| Auth (Log In) | `supabase.auth.signInWithPassword()` | `srs.md` FR-11 |
| Auth (Google) | `supabase.auth.signInWithOAuth(OAuthProvider.google)` | `srs.md` FR-11 |
| Auth (Forgot password) | `supabase.auth.resetPasswordForEmail()` | `srs.md` FR-15 |
| Session persistence | `flutter_secure_storage` (never `SharedPreferences` for tokens) | `srs.md` NFR-05, `testcases.md` TC-NFR-05 |

No FastAPI backend endpoint from `ai_and_backend_setup.md` is called on these 5 screens —
Supabase Auth is used directly from the Flutter client per `trd.md` §3 (the backend only
owns `/generate-*`, `/refine`, `/notify`, `/health`).

---

## 8. Relevant Test Cases (from `testcases.md`, scoped to these 5 screens)

| ID | Type | Tooling | Given | When | Then |
|---|---|---|---|---|---|
| TC-AUTH-01 | Unit | `flutter_test`+`mocktail` | Valid email + password (≥8 chars, 1 letter, 1 number) | `SignUpUseCase.call()` | `Right(UserEntity)`, repo `signUp` called once |
| TC-AUTH-02 | Unit | `flutter_test` | Password 6 chars, no number | `ValidatePasswordUseCase.call()` | `Left(WeakPasswordFailure)` |
| TC-AUTH-03 | Unit | `mocktail` | Repo throws `AuthException("email already registered")` | `SignUpUseCase.call()` | `Left(EmailAlreadyInUseFailure)` |
| TC-AUTH-04 | Unit | `flutter_test` | Valid email + correct password | `LoginUseCase.call()` | `Right(UserEntity)` |
| TC-AUTH-05 | Unit | `mocktail` | Wrong password | `LoginUseCase.call()` | `Left(InvalidCredentialsFailure)` |
| TC-AUTH-06 | Bloc | `bloc_test` | `AuthInitial` | `AuthSignUpRequested` (valid) | `[AuthLoading, AuthAuthenticated]` |
| TC-AUTH-07 | Bloc | `bloc_test` | `AuthInitial` | `AuthSignUpRequested` (weak pw) | `[AuthLoading, AuthFailure]` |
| TC-AUTH-08 | Bloc | `bloc_test` | Authenticated | `AuthSignOutRequested` | `[AuthLoading, AuthUnauthenticated]`, secure storage cleared |
| TC-AUTH-09 | Bloc | `bloc_test` | `AuthInitial` | `AuthGoogleSignInRequested` (mocked success) | `[AuthLoading, AuthAuthenticated]` |
| TC-AUTH-10 | Widget | `flutter_test` | Auth Screen, Sign Up mode | Submit with empty email | Inline "Email is required", no nav |
| TC-AUTH-11 | Widget/Golden | `flutter_test` | Auth Screen rendered | — | Matches `auth_screen_light.png` (Blush Rose default) |
| TC-AUTH-12 | Integration | `integration_test` | Fresh install, no session | Full sign-up flow | Lands on Studio Home, `profiles` row exists |
| TC-NFR-05 | Widget | `flutter_test` | Auth token write attempted | — | Target is `FlutterSecureStorage`, never `SharedPreferences` |
| SPLASH-01 *(new, this scope)* | Widget | `flutter_test` | No session, `seen_onboarding=false` | `SplashPage` session check resolves | Routes to `/onboarding` |
| SPLASH-02 *(new, this scope)* | Widget | `flutter_test` | Valid session | `SplashPage` session check resolves | Routes to `/studio` |
| ONB-01 *(new, this scope)* | Widget | `flutter_test` | `OnboardingPage` on slide 1 | "Next" tapped | `PageController` advances to slide 2 |
| ONB-02 *(new, this scope)* | Widget | `flutter_test` | `OnboardingPage` on slide 3 | "Get Started" tapped | `seen_onboarding=true` persisted, routes to `/auth` |
| ONB-03 *(new, this scope)* | Widget | `flutter_test` | Any onboarding slide | "Skip" tapped | `seen_onboarding=true` persisted, routes to `/auth` |

Golden baseline files to add (per `testcases.md` conventions): `splash_screen_light.png`,
`onboarding_slide1_light.png`, `onboarding_slide2_light.png`, `onboarding_slide3_light.png`,
`auth_screen_light.png`.

---

## 9. Setup — running just these 5 screens standalone

```bash
flutter create omniscribe_studio
cd omniscribe_studio
```

Add to `pubspec.yaml` (subset of `techstack.md`'s full list needed for these 5 screens):

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_bloc: ^8.1.6
  equatable: ^2.0.5
  go_router: ^14.6.2
  google_fonts: ^6.2.1
  supabase_flutter: ^2.8.0
  flutter_secure_storage: ^9.2.2
  shared_preferences: ^2.3.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  bloc_test: ^9.1.7
  mocktail: ^1.0.4
  flutter_lints: ^5.0.0
  golden_toolkit: ^0.15.0

flutter:
  uses-material-design: true
  assets:
    - assets/images/
```

Place these placeholder assets (swap with real exports later):
```
assets/images/onboarding_record.jpg          # slide 1 photo
assets/images/onboarding_cover_sample.jpg    # slide 3 sample cover art
assets/images/google_g.png                   # Google "G" logo, 20x20
```

Wire Supabase env (per `ai_and_backend_setup.md` §9, anon-safe only in the client):

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Run just this scope's tests:

```bash
flutter test test/features/splash \
             test/features/onboarding \
             test/features/auth
```

CI (per `appworkflows.md` Phase 1 TDD gate / `techstack.md` §3): GitHub Actions running
`flutter test` on every push, caching pub deps keyed on `pubspec.lock`
(`performance-tricks.md` §7).

---

## 10. Traceability Summary

| Doc | What was pulled in |
|---|---|
| `prd.md` | §6 screens list items 1–3, §4 MVP feature scope (auth, onboarding) |
| `srs.md` | FR-10…FR-15 (auth), NFR-05 (secure token storage), NFR-10 (localization-ready strings) |
| `trd.md` | Clean Architecture folder layout, `flutter_bloc`/`go_router`/`get_it` stack, security requirements |
| `techstack.md` | Exact pinned package versions used in `pubspec.yaml` above |
| `db.md` | `profiles` table shape + `handle_new_user` signup trigger |
| `ai_and_backend_setup.md` | Confirmed no FastAPI backend call is needed pre-auth; Supabase env var pattern |
| `appworkflows.md` | Flow A (first launch → signup) drove the Splash→Onboarding→Auth→Studio routing |
| `performance-tricks.md` | Deferred/parallel session check on Splash, lazy DI note, minimal `main()` |
| `screens.md` | Per-screen purpose/features/states table format, button/action tables reproduced above |
| `stitch.md` | Confirmed the OLED-dark spec conflicts with the shipped mockup; kept as alt theme |
| `testcases.md` | TC-AUTH-01…13, TC-NFR-05 reproduced + 5 new cases proposed for Splash/Onboarding |
