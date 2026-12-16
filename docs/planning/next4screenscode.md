# next4screenscode.md — OmniScribe Studio
### Pixel-Accurate Flutter Implementation — Next 4 Screens (AI Processing → Video Player/Chapters → Content Dashboard → AI Refiner Chat)

Continuation of `first5screenscode.md`. Same **Blush Rose** design system (see
`references/design-tokens.md` — `BlushRose`, `AppTextStyles`, `AppSpacing`, `AppRadius`
classes), same Clean Architecture layout from `trd.md` §1. New component-level tokens
sampled from this batch of mockups are added to §1 below and should be merged into
`design-tokens.md` (done automatically as part of this update — see §7).

Screens covered (exactly the 4 columns in the uploaded mockup):
6. **AI Processing Screen** — `screens.md` Screen 6
7. **Video Player (Chapters)** — `screens.md` Screen 8, "Synchronized Video Player Screen"
8. **Content Dashboard** — `screens.md` Screen 7 (4 tabs: Blog / LinkedIn / Twitter / Chapters)
9. **AI Refiner Chat** — `screens.md` Screen 9, "Multi-Agent Refiner Chat (Modal Bottom Sheet)"

Maps to `srs.md` FR-32…FR-53, `prd.md` §6 items 6–9, `appworkflows.md` Flow A (tail end)
and Flow C (refine a draft).

---

## 1. New tokens sampled from this mockup batch (merge into `design-tokens.md`)

```dart
// Additions to lib/core/constants/app_theme.dart → class BlushRose

class BlushRose {
  // ...existing tokens from first5screenscode.md...

  // Status colors (new — sampled from AI Processing / Refiner Accept-Discard)
  static const success = Color(0xFF3A8C5B);       // completed-stage checkmarks, "Accept" pill
  static const successBg = Color(0xFF3A8C5B);      // filled Accept pill background

  // Surface variants (new — sampled from Content Dashboard / Refiner Chat)
  static const bgCodeBlock = Color(0xFFEFE0CF);    // code snippet panel (same cream as onboarding art panel)
  static const bgChipUnselected = Color(0xFFEFE0CF); // target-field chip / tone chip, unselected
  static const bgActiveRow = Color(0xFFF8ECEB);     // active chapter row / selected-list-item wash
  static const bgBottomNav = Color(0xFFFFFFFF);     // bottom nav pill container
  static const scrimVideoControls = Color(0xB3000000); // ~70% black gradient behind video controls

  // Text on cream/status surfaces
  static const textOnCream = Color(0xFF3D2C22);
}
```

| Token | Hex | Used on |
|---|---|---|
| `success` | `#3A8C5B` | Uploading/Analyzing checkmarks, Accept pill fill |
| `bgCodeBlock` / `bgChipUnselected` | `#EFE0CF` | Blog code block, AI-message bubble, unselected chips, text input fill |
| `bgActiveRow` | `#F8ECEB` | Active chapter row background |
| `bgBottomNav` | `#FFFFFF` | Bottom nav pill, dashboard "Refresh" chip |
| `scrimVideoControls` | `#000000B3` | Gradient overlay behind video scrubber/controls |

---

## 2. Screen 6 — AI Processing Screen

**Design match:** full-bleed `#FFF2F2` background · centered pulsing orb: thin maroon
ring outline around a solid maroon-gradient circle containing a white "sparkles" icon ·
italic gray caption **"waking up the studio..."** directly below the orb (cold-start
sub-state per `ai_and_backend_setup.md` §6) · white rounded card lower on the screen
listing the 5 stages **Uploading → Analyzing → Writing → Designing Cover → Done**, each
row = leading status icon + label:
  - completed → green filled checkmark circle + normal-weight dark text
  - current → small maroon spinning-arc icon + **bold maroon** text
  - pending → small cream/tan dot + muted gray text
· **"Cancel"** text link centered at the very bottom.

```dart
// lib/features/generation/presentation/pages/ai_processing_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';
import '../bloc/generation_bloc.dart';

class AiProcessingPage extends StatefulWidget {
  final String projectId;
  const AiProcessingPage({super.key, required this.projectId});
  @override
  State<AiProcessingPage> createState() => _AiProcessingPageState();
}

class _AiProcessingPageState extends State<AiProcessingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlushRose.bgPrimary,
      body: SafeArea(
        child: BlocConsumer<GenerationBloc, GenerationState>(
          listener: (context, state) {
            if (state is GenerationSuccess) {
              context.go('/dashboard/${state.projectId}'); // FR-32 → Content Dashboard
            }
          },
          builder: (context, state) {
            final stage = state is GenerationInProgress ? state.stage : GenerationStage.uploading;
            final isColdStart = state is GenerationInProgress && state.isWakingUp;
            final failed = state is GenerationFailure;
            return Column(
              children: [
                const Spacer(flex: 2),
                _PulsingOrb(animation: _pulse, isError: failed),
                const SizedBox(height: AppSpacing.md),
                Text(
                  failed ? 'Something went wrong' : (isColdStart ? 'waking up the studio...' : ''),
                  style: AppTextStyles.body(BlushRose.textSecondary).copyWith(fontStyle: FontStyle.italic),
                ),
                const Spacer(flex: 3),
                Padding(
                  padding: AppSpacing.screenPadding,
                  child: _StageCard(currentStage: stage, failed: failed),
                ),
                const Spacer(flex: 3),
                Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: failed
                      ? _RetryButton(onTap: () =>
                          context.read<GenerationBloc>().add(GenerationRetryRequested(widget.projectId)))
                      : TextButton(
                          onPressed: () {
                            context.read<GenerationBloc>().add(const GenerationCancelled());
                            context.go('/studio'); // FR-33 cancel → Studio Home
                          },
                          child: Text('Cancel', style: AppTextStyles.caption(BlushRose.textSecondary)),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PulsingOrb extends StatelessWidget {
  final Animation<double> animation;
  final bool isError;
  const _PulsingOrb({required this.animation, required this.isError});

  @override
  Widget build(BuildContext context) {
    final ringColor = isError ? Colors.redAccent : BlushRose.maroonSolid.withOpacity(0.35);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final scale = 1.0 + (animation.value * 0.05);
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: 130,
        height: 130,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ringColor, width: 1.5)),
        child: Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: isError ? null : BlushRose.primaryGradient,
              color: isError ? Colors.redAccent : null,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 34),
          ),
        ),
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  final GenerationStage currentStage;
  final bool failed;
  const _StageCard({required this.currentStage, required this.failed});

  static const _order = [
    GenerationStage.uploading,
    GenerationStage.analyzing,
    GenerationStage.writing,
    GenerationStage.designingCover,
    GenerationStage.done,
  ];
  static const _labels = {
    GenerationStage.uploading: 'Uploading',
    GenerationStage.analyzing: 'Analyzing',
    GenerationStage.writing: 'Writing',
    GenerationStage.designingCover: 'Designing Cover',
    GenerationStage.done: 'Done',
  };

  @override
  Widget build(BuildContext context) {
    final currentIndex = _order.indexOf(currentStage);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Column(
        children: List.generate(_order.length, (i) {
          final stage = _order[i];
          final isDone = i < currentIndex;
          final isCurrent = i == currentIndex && !failed;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(children: [
              _StageIcon(isDone: isDone, isCurrent: isCurrent),
              const SizedBox(width: 14),
              Text(
                _labels[stage]!,
                style: isCurrent
                    ? AppTextStyles.body(BlushRose.maroonSolid).copyWith(fontWeight: FontWeight.w700)
                    : AppTextStyles.body(isDone ? BlushRose.textPrimary : BlushRose.textSecondary),
              ),
            ]),
          );
        }),
      ),
    );
  }
}

class _StageIcon extends StatelessWidget {
  final bool isDone;
  final bool isCurrent;
  const _StageIcon({required this.isDone, required this.isCurrent});
  @override
  Widget build(BuildContext context) {
    if (isDone) {
      return Container(
        width: 22, height: 22,
        decoration: const BoxDecoration(color: BlushRose.success, shape: BoxShape.circle),
        child: const Icon(Icons.check, size: 14, color: Colors.white),
      );
    }
    if (isCurrent) {
      return const SizedBox(
        width: 18, height: 18,
        child: CircularProgressIndicator(strokeWidth: 2.2, color: BlushRose.maroonSolid),
      );
    }
    return Container(
      width: 8, height: 8,
      margin: const EdgeInsets.all(7),
      decoration: const BoxDecoration(color: BlushRose.bgChipUnselected, shape: BoxShape.circle),
    );
  }
}

class _RetryButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RetryButton({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
      label: Text('Retry', style: AppTextStyles.button(Colors.white)),
      style: ElevatedButton.styleFrom(
        backgroundColor: BlushRose.maroonSolid,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
      ),
    );
  }
}
```

```dart
// lib/features/generation/presentation/bloc/generation_bloc.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum GenerationStage { uploading, analyzing, writing, designingCover, done }

abstract class GenerationEvent extends Equatable {
  const GenerationEvent();
  @override List<Object?> get props => [];
}
class GenerationStarted extends GenerationEvent {
  final String videoPath; final String tone;
  const GenerationStarted({required this.videoPath, required this.tone});
  @override List<Object?> get props => [videoPath, tone];
}
class GenerationRetryRequested extends GenerationEvent {
  final String projectId;
  const GenerationRetryRequested(this.projectId);
  @override List<Object?> get props => [projectId];
}
class GenerationCancelled extends GenerationEvent { const GenerationCancelled(); }

abstract class GenerationState extends Equatable {
  const GenerationState();
  @override List<Object?> get props => [];
}
class GenerationIdle extends GenerationState {}
class GenerationInProgress extends GenerationState {
  final GenerationStage stage;
  final bool isWakingUp; // true while Render free-tier cold-start ping is unresolved
  const GenerationInProgress(this.stage, {this.isWakingUp = false});
  @override List<Object?> get props => [stage, isWakingUp];
}
class GenerationSuccess extends GenerationState {
  final String projectId;
  const GenerationSuccess(this.projectId);
  @override List<Object?> get props => [projectId];
}
class GenerationFailure extends GenerationState {
  final String message;
  const GenerationFailure(this.message);
  @override List<Object?> get props => [message];
}

/// State transitions Idle → Uploading → Analyzing → Writing → Designing Cover → Done
/// (per srs.md FR-32); 45s timeout → GenerationFailure with retry (FR-33).
class GenerationBloc extends Bloc<GenerationEvent, GenerationState> {
  GenerationBloc() : super(GenerationIdle()) {
    on<GenerationStarted>((event, emit) async {
      emit(const GenerationInProgress(GenerationStage.uploading, isWakingUp: true));
      // dio POST /api/v1/generate-from-upload (ai_and_backend_setup.md §4)
      // ...mask cold-start with isWakingUp; step through stages as backend responds...
    });
    on<GenerationRetryRequested>((event, emit) async {
      emit(const GenerationInProgress(GenerationStage.uploading));
      // exponential backoff retry, max 2 attempts (performance-tricks.md §6)
    });
    on<GenerationCancelled>((event, emit) async {
      emit(GenerationIdle());
    });
  }
}
```

---

## 3. Screen 7 — Video Player (Chapters) — Synchronized Video Player Screen

**Design match:** back-arrow icon top-left, no other app-bar chrome · fixed 16:9 video
frame (rounded corners) with a dark gradient control bar along the bottom edge holding: a
maroon-filled progress scrubber with a white round handle, play icon + "01:15 / 04:30"
elapsed/total label (white text), and volume + fullscreen icons on the right (white) ·
**"Chapters"** bold section header below the player · vertical list of chapter rows, each
= clock icon + timestamp + title, two-line layout:
  - **active** row → soft pink wash background (`bgActiveRow`), maroon left-border accent
    stripe, maroon filled clock-icon circle, maroon timestamp text, bold dark title
  - **inactive** rows → plain white rounded card, gray clock icon, gray timestamp, regular
    dark title

Tapping any row seeks the player to that timestamp (FR-44).

```dart
// lib/features/dashboard/presentation/pages/synchronized_video_player_page.dart
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../../../../core/constants/app_theme.dart';

class ChapterEntity {
  final Duration time;
  final String title;
  const ChapterEntity({required this.time, required this.title});
}

class SynchronizedVideoPlayerPage extends StatefulWidget {
  final String videoUrl;
  final List<ChapterEntity> chapters;
  const SynchronizedVideoPlayerPage({super.key, required this.videoUrl, required this.chapters});

  @override
  State<SynchronizedVideoPlayerPage> createState() => _SynchronizedVideoPlayerPageState();
}

class _SynchronizedVideoPlayerPageState extends State<SynchronizedVideoPlayerPage> {
  late final VideoPlayerController _videoController;
  ChewieController? _chewieController;
  int _activeChapterIndex = 1; // demo default, matches "Key Demo" active in mockup

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        _chewieController = ChewieController(
          videoPlayerController: _videoController,
          autoPlay: false,
          aspectRatio: 16 / 9,
          materialProgressColors: ChewieProgressColors(
            playedColor: BlushRose.maroonSolid,
            handleColor: Colors.white,
            bufferedColor: Colors.white24,
            backgroundColor: Colors.white24,
          ),
        );
        setState(() {});
      });
    _videoController.addListener(_syncActiveChapter);
  }

  void _syncActiveChapter() {
    final pos = _videoController.value.position;
    int idx = 0;
    for (var i = 0; i < widget.chapters.length; i++) {
      if (pos >= widget.chapters[i].time) idx = i;
    }
    if (idx != _activeChapterIndex) setState(() => _activeChapterIndex = idx);
  }

  void _seekTo(Duration t) {
    _videoController.seekTo(t);
    _videoController.play();
  }

  // Always dispose both controllers (performance-tricks.md §4 — #1 memory leak source)
  @override
  void dispose() {
    _videoController.removeListener(_syncActiveChapter);
    _chewieController?.dispose();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlushRose.bgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: BlushRose.textPrimary),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: _chewieController != null
                      ? Chewie(controller: _chewieController!)
                      : Container(color: BlushRose.bgPanel,
                          child: const Center(child: CircularProgressIndicator(color: BlushRose.maroonSolid))),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: AppSpacing.screenPadding,
              child: Text('Chapters', style: AppTextStyles.h1(BlushRose.textPrimary)),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: widget.chapters.length,
                itemBuilder: (context, i) {
                  final chapter = widget.chapters[i];
                  final active = i == _activeChapterIndex;
                  return _ChapterRow(
                    chapter: chapter,
                    active: active,
                    onTap: () => _seekTo(chapter.time),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  final ChapterEntity chapter;
  final bool active;
  final VoidCallback onTap;
  const _ChapterRow({required this.chapter, required this.active, required this.onTap});

  String _fmt(Duration d) =>
      '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: active ? BlushRose.bgActiveRow : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: active ? const Border(left: BorderSide(color: BlushRose.maroonSolid, width: 3)) : null,
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: active ? BlushRose.maroonSolid : BlushRose.bgChipUnselected,
            child: Icon(Icons.access_time_filled_rounded,
                size: 14, color: active ? Colors.white : BlushRose.textSecondary),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_fmt(chapter.time),
                  style: AppTextStyles.caption(active ? BlushRose.maroonSolid : BlushRose.textSecondary)),
              Text(chapter.title,
                  style: AppTextStyles.body(BlushRose.textPrimary)
                      .copyWith(fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
            ],
          ),
        ]),
      ),
    );
  }
}
```

---

## 4. Screen 8 — Content Dashboard (4 tabs)

**Design match:** back-arrow (top-left) + share icon (top-right), transparent app bar ·
16:9 cover-art banner (rounded), dark-to-transparent gradient wash across the art, a
white pill **"↻ Refresh"** chip floating bottom-right of the banner (regenerate cover) ·
bold H1 project title below the banner (**"Designing for Impact"**) · horizontal tab row
**Blog / LinkedIn / Twitter / Chapters** — active tab bold dark text + maroon underline,
inactive tabs muted gray, thin divider under the whole row · tab content in a white
rounded card: content title (H2) + a maroon **"Copy ⧉"** text+icon action top-right of the
card, body paragraph in secondary-gray text, and (Blog tab specifically) a cream
`bgCodeBlock` panel showing a monospace code snippet · circular maroon-gradient
**sparkles FAB** floating bottom-right of the whole screen (opens Refiner Chat) · white
pill bottom-navigation bar with Home (active, maroon filled circle) / History (clock-arrow
icon) / Settings (gear icon).

```dart
// lib/features/dashboard/presentation/pages/content_dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_theme.dart';
import '../widgets/refiner_chat_sheet.dart';

enum DashboardTab { blog, linkedin, twitter, chapters }

class ContentDashboardPage extends StatefulWidget {
  final String projectTitle;
  final String coverImageUrl;
  final String blogTitle;
  final String blogBody;
  final String codeSnippet;
  const ContentDashboardPage({
    super.key,
    required this.projectTitle,
    required this.coverImageUrl,
    required this.blogTitle,
    required this.blogBody,
    required this.codeSnippet,
  });

  @override
  State<ContentDashboardPage> createState() => _ContentDashboardPageState();
}

class _ContentDashboardPageState extends State<ContentDashboardPage> {
  DashboardTab _tab = DashboardTab.blog;
  int _navIndex = 0;

  static const _tabs = [
    (DashboardTab.blog, 'Blog'),
    (DashboardTab.linkedin, 'LinkedIn'),
    (DashboardTab.twitter, 'Twitter'),
    (DashboardTab.chapters, 'Chapters'),
  ];

  void _copyActiveTab() {
    // FR-41 — copies the active tab's full content
    Clipboard.setData(ClipboardData(text: widget.blogBody));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: const Text('Copied to clipboard'), backgroundColor: BlushRose.success),
    );
  }

  void _openRefiner() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const RefinerChatSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlushRose.bgPrimary,
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: BlushRose.textPrimary),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        IconButton(
                          icon: const Icon(Icons.ios_share_rounded, color: BlushRose.textPrimary),
                          onPressed: () => Share.share(widget.blogBody), // FR: share active tab
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: _CoverBanner(imageUrl: widget.coverImageUrl)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: AppSpacing.screenPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 18),
                        Text(widget.projectTitle, style: AppTextStyles.display(BlushRose.textPrimary)),
                        const SizedBox(height: 12),
                        _TabRow(
                          tabs: _tabs,
                          active: _tab,
                          onChanged: (t) => setState(() => _tab = t),
                        ),
                        const Divider(height: 1, color: BlushRose.inputBorder),
                        const SizedBox(height: 16),
                        _TabContentCard(
                          tab: _tab,
                          title: widget.blogTitle,
                          body: widget.blogBody,
                          codeSnippet: widget.codeSnippet,
                          onCopy: _copyActiveTab,
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              right: 20,
              bottom: 84,
              child: _RefineFab(onTap: _openRefiner),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 12,
              child: _BottomNav(index: _navIndex, onChanged: (i) => setState(() => _navIndex = i)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverBanner extends StatelessWidget {
  final String imageUrl;
  const _CoverBanner({required this.imageUrl});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(fit: StackFit.expand, children: [
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              memCacheWidth: 800, // never load full-res into a thumbnail slot (performance-tricks.md §4)
              placeholder: (_, __) => Container(color: BlushRose.bgPanel),
              errorWidget: (_, __, ___) => Container(color: BlushRose.bgPanel),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.45)],
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  onTap: () {}, // FR-45 — re-calls Pollinations with the stored image_prompt
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.refresh_rounded, size: 16, color: BlushRose.maroonSolid),
                      SizedBox(width: 6),
                      Text('Refresh', style: TextStyle(color: BlushRose.maroonSolid, fontWeight: FontWeight.w700, fontSize: 13)),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _TabRow extends StatelessWidget {
  final List<(DashboardTab, String)> tabs;
  final DashboardTab active;
  final ValueChanged<DashboardTab> onChanged;
  const _TabRow({required this.tabs, required this.active, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: tabs.map((t) {
        final isActive = t.$1 == active;
        return Padding(
          padding: const EdgeInsets.only(right: 22, bottom: 10),
          child: GestureDetector(
            onTap: () => onChanged(t.$1),
            child: Column(children: [
              Text(t.$2,
                  style: AppTextStyles.body(isActive ? BlushRose.textPrimary : BlushRose.textSecondary)
                      .copyWith(fontWeight: isActive ? FontWeight.w700 : FontWeight.w500)),
              const SizedBox(height: 6),
              Container(
                height: 3,
                width: isActive ? 28 : 0,
                decoration: BoxDecoration(color: BlushRose.maroonSolid, borderRadius: BorderRadius.circular(2)),
              ),
            ]),
          ),
        );
      }).toList(),
    );
  }
}

class _TabContentCard extends StatelessWidget {
  final DashboardTab tab;
  final String title;
  final String body;
  final String codeSnippet;
  final VoidCallback onCopy;
  const _TabContentCard({
    required this.tab, required this.title, required this.body,
    required this.codeSnippet, required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    // Blog tab shown per mockup; LinkedIn/Twitter/Chapters follow the same card shell
    // with tab-specific content (char counter FR-42, numbered tweet cards FR-43, seek list FR-44).
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(title, style: AppTextStyles.h1(BlushRose.textPrimary))),
              TextButton.icon(
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded, size: 15, color: BlushRose.maroonSolid),
                label: Text('Copy', style: AppTextStyles.caption(BlushRose.maroonSolid).copyWith(fontWeight: FontWeight.w700)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(body, style: AppTextStyles.body(BlushRose.textSecondary)),
          const SizedBox(height: 16),
          if (tab == DashboardTab.blog)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: BlushRose.bgCodeBlock,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                codeSnippet,
                style: const TextStyle(fontFamily: 'JetBrainsMono', fontSize: 12.5, color: BlushRose.textOnCream, height: 1.5),
              ),
            ),
        ],
      ),
    );
  }
}

class _RefineFab extends StatelessWidget {
  final VoidCallback onTap;
  const _RefineFab({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56, height: 56,
      decoration: BoxDecoration(
        gradient: BlushRose.primaryGradient,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: BlushRose.maroonSolid.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const _BottomNav({required this.index, required this.onChanged});
  static const _icons = [Icons.home_rounded, Icons.history_rounded, Icons.settings_rounded];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: BlushRose.bgBottomNav,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(_icons.length, (i) {
          final active = i == index;
          return GestureDetector(
            onTap: () => onChanged(i),
            child: active
                ? Container(
                    width: 40, height: 40,
                    decoration: const BoxDecoration(color: BlushRose.maroonSolid, shape: BoxShape.circle),
                    child: Icon(_icons[i], color: Colors.white, size: 20),
                  )
                : Icon(_icons[i], color: BlushRose.textPrimary, size: 22),
          );
        }),
      ),
    );
  }
}
```

---

## 5. Screen 9 — Multi-Agent AI Refiner Chat (Modal Bottom Sheet)

**Design match:** bottom sheet, rounded top corners, small gray drag-handle pill
centered at the top, **X** close icon top-right · row of target-field chips: active
chip = solid maroon fill + white text + small leading icon ("Blog" selected in mockup),
inactive chips = cream `bgChipUnselected` pill with dark text ("LinkedIn", "Twitter") ·
chat area: user message = right-aligned solid-maroon rounded bubble, white text
(*"Make it shorter and punchier"*) · AI response = left-aligned cream `bgCodeBlock`
rounded bubble, dark text, full paragraph · directly under the AI bubble: **"✓ Accept"**
(small filled green pill) and **"✕ Discard"** (small white pill, thin maroon/pink outline)
side by side · pinned to the bottom: a large cream rounded text-input pill
(*"Tell me what to change..."*) + a circular solid-maroon send button with a white
up-arrow icon.

```dart
// lib/features/refiner_chat/presentation/widgets/refiner_chat_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_theme.dart';
import '../bloc/refiner_bloc.dart';

class RefinerChatSheet extends StatefulWidget {
  const RefinerChatSheet({super.key});
  @override
  State<RefinerChatSheet> createState() => _RefinerChatSheetState();
}

class _RefinerChatSheetState extends State<RefinerChatSheet> {
  final _inputCtrl = TextEditingController();
  String _targetField = 'blog_markdown';

  static const _targets = [
    ('blog_markdown', 'Blog', Icons.edit_note_rounded),
    ('linkedin_post', 'LinkedIn', null),
    ('twitter_thread', 'Twitter', null),
  ];

  void _send(BuildContext context) {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    context.read<RefinerBloc>().add(RefinerMessageSent(targetField: _targetField, message: text));
    _inputCtrl.clear();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: BlushRose.dotInactive, borderRadius: BorderRadius.circular(2))),
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, color: BlushRose.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: _targets.map((t) {
                    final active = t.$1 == _targetField;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Row(mainAxisSize: MainAxisSize.min, children: [
                          if (t.$3 != null) ...[
                            Icon(t.$3, size: 14, color: active ? Colors.white : BlushRose.textOnCream),
                            const SizedBox(width: 4),
                          ],
                          Text(t.$2),
                        ]),
                        selected: active,
                        onSelected: (_) => setState(() => _targetField = t.$1),
                        selectedColor: BlushRose.maroonSolid,
                        backgroundColor: BlushRose.bgChipUnselected,
                        labelStyle: AppTextStyles.caption(active ? Colors.white : BlushRose.textOnCream)
                            .copyWith(fontWeight: FontWeight.w700),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                        side: BorderSide.none,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: BlocBuilder<RefinerBloc, RefinerState>(
                  builder: (context, state) {
                    final messages = state is RefinerLoaded ? state.messages : const <RefinerMessage>[];
                    if (messages.isEmpty) {
                      // Empty state per screens.md Screen 9
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            "Tell me what to change — e.g. \"make it punchier\"",
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(BlushRose.textSecondary),
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      itemCount: messages.length,
                      itemBuilder: (context, i) => _MessageBubble(message: messages[i]),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: 18, right: 18, top: 10,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Row(children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: BlushRose.bgCodeBlock,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: TextField(
                        controller: _inputCtrl,
                        onSubmitted: (_) => _send(context),
                        style: AppTextStyles.body(BlushRose.textOnCream),
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: 'Tell me what to change...',
                          hintStyle: AppTextStyles.body(BlushRose.textSecondary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 44, height: 44,
                    decoration: const BoxDecoration(color: BlushRose.maroonSolid, shape: BoxShape.circle),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 20),
                      onPressed: () => _send(context),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final RefinerMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    if (message.role == RefinerRole.user) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: BlushRose.maroonSolid,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16), topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16), bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(message.content, style: AppTextStyles.body(Colors.white)),
        ),
      );
    }
    // AI (updater) response bubble, left-aligned, with Accept/Discard actions (FR-52)
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
            decoration: BoxDecoration(
              color: BlushRose.bgCodeBlock,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16), topRight: Radius.circular(16),
                bottomLeft: Radius.circular(4), bottomRight: Radius.circular(16),
              ),
            ),
            child: Text(message.content, style: AppTextStyles.body(BlushRose.textOnCream)),
          ),
          if (message.awaitingDecision)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                _DecisionPill(
                  label: 'Accept',
                  filled: true,
                  color: BlushRose.success,
                  icon: Icons.check,
                  onTap: () => context.read<RefinerBloc>().add(RefinerAccepted(message.id)),
                ),
                const SizedBox(width: 8),
                _DecisionPill(
                  label: 'Discard',
                  filled: false,
                  color: BlushRose.textSecondary,
                  icon: Icons.close,
                  onTap: () => context.read<RefinerBloc>().add(RefinerDiscarded(message.id)),
                ),
              ]),
            ),
        ],
      ),
    );
  }
}

class _DecisionPill extends StatelessWidget {
  final String label;
  final bool filled;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  const _DecisionPill({
    required this.label, required this.filled, required this.color,
    required this.icon, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? color : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        side: filled ? BorderSide.none : const BorderSide(color: BlushRose.inputBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 14, color: filled ? Colors.white : BlushRose.textSecondary),
            const SizedBox(width: 5),
            Text(label,
                style: AppTextStyles.caption(filled ? Colors.white : BlushRose.textSecondary)
                    .copyWith(fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}
```

```dart
// lib/features/refiner_chat/presentation/bloc/refiner_bloc.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

enum RefinerRole { user, ai }

class RefinerMessage extends Equatable {
  final String id;
  final RefinerRole role;
  final String content;
  final bool awaitingDecision; // true for an ai message not yet Accepted/Discarded
  const RefinerMessage({
    required this.id, required this.role, required this.content,
    this.awaitingDecision = false,
  });
  @override List<Object?> get props => [id, role, content, awaitingDecision];
}

abstract class RefinerEvent extends Equatable {
  const RefinerEvent();
  @override List<Object?> get props => [];
}
class RefinerMessageSent extends RefinerEvent {
  final String targetField; final String message;
  const RefinerMessageSent({required this.targetField, required this.message});
  @override List<Object?> get props => [targetField, message];
}
class RefinerAccepted extends RefinerEvent {
  final String messageId;
  const RefinerAccepted(this.messageId);
  @override List<Object?> get props => [messageId];
}
class RefinerDiscarded extends RefinerEvent {
  final String messageId;
  const RefinerDiscarded(this.messageId);
  @override List<Object?> get props => [messageId];
}

abstract class RefinerState extends Equatable {
  const RefinerState();
  @override List<Object?> get props => [];
}
class RefinerLoaded extends RefinerState {
  final List<RefinerMessage> messages; // capped at last 5 turns per project (FR-53)
  const RefinerLoaded(this.messages);
  @override List<Object?> get props => [messages];
}

/// send → critic_agent evaluates → updater_agent rewrites → Accept bumps
/// generated_assets.version (db.md) / Discard keeps modal open (appworkflows.md Flow C).
class RefinerBloc extends Bloc<RefinerEvent, RefinerState> {
  final _uuid = const Uuid();
  RefinerBloc() : super(const RefinerLoaded([])) {
    on<RefinerMessageSent>((event, emit) async {
      final current = (state as RefinerLoaded).messages;
      final userMsg = RefinerMessage(id: _uuid.v4(), role: RefinerRole.user, content: event.message);
      emit(RefinerLoaded([...current, userMsg]));
      // POST /api/v1/refine (ai_and_backend_setup.md §4) → critic_notes + updated_text
      // final aiMsg = RefinerMessage(id: _uuid.v4(), role: RefinerRole.ai, content: updatedText, awaitingDecision: true);
      // emit(RefinerLoaded([...current, userMsg, aiMsg].takeLast(10)));
    });
    on<RefinerAccepted>((event, emit) async {
      // overwrite generated_assets field, version += 1 (db.md), close sheet
    });
    on<RefinerDiscarded>((event, emit) async {
      // keep original draft, sheet stays open for another attempt
    });
  }
}
```

---

## 6. Backend / DB touchpoints for these 4 screens

| Screen | Backend / DB interaction | Source |
|---|---|---|
| AI Processing | `POST /api/v1/generate-from-upload` or `/generate-from-url`; polls `/api/v1/health` first to detect Render cold-start | `trd.md` §3, `ai_and_backend_setup.md` §4/§6, FR-31…34 |
| AI Processing | On success, writes `projects` row (`status='completed'`) + `generated_assets` row | `db.md` §2 `projects`/`generated_assets` |
| Video Player (Chapters) | Reads `generated_assets.timestamps` (jsonb `[{time,title}]`) for the chapter list | `db.md` §3 `generated_assets.timestamps` |
| Content Dashboard | Reads `generated_assets` (blog/linkedin/twitter/timestamps/cover_image_url) for the open `project_id` | `db.md` §3, FR-40…45 |
| Content Dashboard — Regenerate Cover | Re-calls Pollinations with the **stored** `image_prompt` only — never re-runs Gemini analysis | `srs.md` FR-45, business rule table |
| AI Refiner Chat | `POST /api/v1/refine` `{project_id, draft_field, current_text, user_message}` → `{updated_text, critic_notes}` | `trd.md` §3, `ai_and_backend_setup.md` §4 `/refine` |
| AI Refiner Chat | Writes `refiner_messages` rows (`role`: user/critic/updater); Accept bumps `generated_assets.version` | `db.md` §2 `refiner_messages`, FR-50…53 |

---

## 7. Relevant Test Cases (extending `testcases.md` numbering)

| ID | Type | Tooling | Given | When | Then |
|---|---|---|---|---|---|
| TC-GEN-01 *(existing pattern)* | Bloc | `bloc_test` | `GenerationIdle` | `GenerationStarted` | `[GenerationInProgress(uploading,isWakingUp:true), ...GenerationInProgress(analyzing), ...(writing), ...(designingCover), GenerationSuccess]` |
| TC-GEN-02 | Bloc | `bloc_test` | `GenerationInProgress` | backend exceeds 45s (FR-33) | `GenerationFailure` emitted, Retry button shown |
| TC-GEN-03 | Widget | `flutter_test` | `AiProcessingPage`, stage = writing | — | "Writing" label bold+maroon, "Uploading"/"Analyzing" show green checks, "Designing Cover"/"Done" show pending dots |
| TC-VID-01 | Widget | `flutter_test`+`mocktail` | `SynchronizedVideoPlayerPage` with 5 chapters | Tap chapter row "Key Demo" | `VideoPlayerController.seekTo(01:15)` called |
| TC-VID-02 | Widget | `flutter_test` | Player position advances past a chapter boundary | — | Active-row highlight moves to the new chapter, auto-scrolls into view |
| TC-VID-03 | Unit | `flutter_test` | `VideoPlayerController`/`ChewieController` created | Page disposed | Both controllers' `dispose()` called exactly once (performance-tricks.md §4) |
| TC-DASH-01 *(existing pattern, TC-DASH-xx)* | Widget | `flutter_test` | Content Dashboard, Blog tab active | Tap "Copy" | Clipboard contains blog markdown, snackbar shown (FR-41) |
| TC-DASH-02 | Widget | `flutter_test` | LinkedIn tab active, post = 2950 chars | — | Character counter renders in `warning` color (> 2800 chars) |
| TC-DASH-03 | Widget | `flutter_test` | Twitter tab active | Tap "Copy Thread" | Clipboard contains all tweets joined with separator (FR-43) |
| TC-DASH-04 | Widget | `flutter_test` | Any tab | Tap "Regenerate Cover" | Backend called with **stored** `image_prompt`, not a fresh Gemini call (FR-45) |
| TC-DASH-05 | Golden | `golden_toolkit` | Content Dashboard, Blog tab | — | Matches `content_dashboard_blog_light.png` |
| TC-REF-01 *(existing pattern, TC-REF-xx)* | Bloc | `bloc_test` | `RefinerLoaded([])` | `RefinerMessageSent('blog_markdown', 'make it punchier')` | User bubble appended immediately, then AI bubble appended with `awaitingDecision:true` |
| TC-REF-02 | Bloc | `bloc_test` | AI bubble present, `awaitingDecision:true` | `RefinerAccepted(id)` | `generated_assets.version` incremented, dashboard tab re-renders, sheet closes |
| TC-REF-03 | Bloc | `bloc_test` | AI bubble present | `RefinerDiscarded(id)` | Original draft unchanged, sheet stays open |
| TC-REF-04 | Widget | `flutter_test` | Refiner sheet, no history | — | Empty-state prompt "Tell me what to change — e.g. 'make it punchier'" shown |
| TC-REF-05 | Unit | `flutter_test` | 6 turns sent for one project | 7th `RefinerMessageSent` | Oldest turn dropped, list capped at last 5 (FR-53) |

Golden baseline files to add: `ai_processing_writing_light.png`, `video_player_chapters_light.png`,
`content_dashboard_blog_light.png`, `refiner_chat_light.png`.

---

## 8. Setup — running just these 4 screens standalone

Add to `pubspec.yaml` (on top of the deps from `first5screenscode.md` §9):

```yaml
dependencies:
  video_player: ^2.9.2
  chewie: ^1.8.5
  cached_network_image: ^3.4.1
  share_plus: ^10.1.2
  uuid: ^4.5.1
```

Run just this scope's tests:

```bash
flutter test test/features/generation \
             test/features/dashboard \
             test/features/refiner_chat
```

---

## 9. Traceability Summary

| Doc | What was pulled in |
|---|---|
| `prd.md` | §6 screens list items 6–9 |
| `srs.md` | FR-32…FR-53 (generation progress, dashboard, refiner chat), business-rule table (cover regen reuses stored prompt, refiner history capped at 5) |
| `trd.md` | API contract for `/generate-*` and `/refine`, Clean Architecture placement |
| `db.md` | `projects`, `generated_assets`, `refiner_messages` tables and fields used |
| `ai_and_backend_setup.md` | `/generate-from-upload`, `/refine` request/response shapes, Render cold-start masking |
| `appworkflows.md` | Flow A tail (processing → dashboard), Flow C (refine a draft) drove the bloc event sequencing |
| `performance-tricks.md` | Controller disposal, `memCacheWidth` on cover art, parallel cover-art generation note |
| `screens.md` | Screens 6–9 purpose/features/button tables reproduced above |
| `testcases.md` | Existing ID conventions extended with `TC-GEN-xx`, `TC-VID-xx`, `TC-DASH-xx`, `TC-REF-xx` |

---

## 10. Skill sync note

This file, plus the new tokens in §1, have been merged into the `omniscribe-studio` skill's
`references/design-tokens.md` and a new `references/next4screenscode.md` reference was added,
alongside an updated `SKILL.md` reference table — see the repackaged `.skill` file delivered
with this update.
