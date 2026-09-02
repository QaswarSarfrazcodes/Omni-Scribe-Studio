import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../injection_container.dart';
import '../../../generation/domain/entities/generation_entity.dart';
import '../../../generation/domain/repositories/generation_repository.dart';

class SynchronizedVideoPlayerPage extends StatefulWidget {
  final String projectId;

  const SynchronizedVideoPlayerPage({
    super.key,
    this.projectId = 'demo-1',
  });

  @override
  State<SynchronizedVideoPlayerPage> createState() => _SynchronizedVideoPlayerPageState();
}

class _SynchronizedVideoPlayerPageState extends State<SynchronizedVideoPlayerPage> {
  int _activeChapterIndex = 0;
  bool _isPlaying = false;
  double _playbackProgress = 0.25;
  double _playbackSpeed = 1.0;
  GenerationEntity? _project;

  @override
  void initState() {
    super.initState();
    _loadProject();
  }

  Future<void> _loadProject() async {
    final repo = sl<GenerationRepository>();
    final project = await repo.getProjectById(widget.projectId);
    if (project != null && mounted) {
      setState(() => _project = project);
    }
  }

  void _seekToChapter(int index) {
    if (_project == null || _project!.timestamps.isEmpty) return;
    setState(() {
      _activeChapterIndex = index;
      _playbackProgress = (index / _project!.timestamps.length).clamp(0.0, 1.0);
    });
  }

  void _toggleSpeed() {
    setState(() {
      if (_playbackSpeed == 1.0) {
        _playbackSpeed = 1.25;
      } else if (_playbackSpeed == 1.25) {
        _playbackSpeed = 1.5;
      } else if (_playbackSpeed == 1.5) {
        _playbackSpeed = 2.0;
      } else {
        _playbackSpeed = 1.0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = _project?.title ?? 'Synchronized Video Playback';
    final timestamps = _project?.timestamps ?? [
      {'time': '00:00', 'title': '01. Introduction & Overview'},
      {'time': '01:15', 'title': '02. Key Demo & Workflow'},
      {'time': '02:40', 'title': '03. Multi-Agent AI System'},
      {'time': '03:55', 'title': '04. Exporting & Next Steps'},
    ];

    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      body: AppAmbientBackground(
        variant: AmbientVariant.glowTop,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: FreshMint.textPrimary),
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/dashboard/${widget.projectId}');
                        }
                      },
                    ),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.h2.copyWith(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),

              // Video Player Glass Container with Custom Controls
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassContainer(
                  padding: EdgeInsets.zero,
                  borderRadius: 24,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0A1F17), Color(0xFF143326)],
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Waveform graphic simulation
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(24, (i) {
                              final h = (15 + (i * 7) % 35).toDouble();
                              return Container(
                                width: 3,
                                height: h,
                                decoration: BoxDecoration(
                                  color: FreshMint.accentFill.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              );
                            }),
                          ),
                          // Play/Pause central toggle
                          GestureDetector(
                            onTap: () => setState(() => _isPlaying = !_isPlaying),
                            child: Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: FreshMint.accentFill,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: FreshMint.accentDeep.withValues(alpha: 0.4),
                                    blurRadius: 20,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                color: FreshMint.accentDeepDark,
                                size: 36,
                              ),
                            ),
                          ),
                          // Video controls overlay
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                      trackHeight: 3,
                                      activeTrackColor: FreshMint.accentFill,
                                      inactiveTrackColor: Colors.white24,
                                      thumbColor: Colors.white,
                                    ),
                                    child: Slider(
                                      value: _playbackProgress,
                                      onChanged: (val) => setState(() => _playbackProgress = val),
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '01:15 / 04:30',
                                        style: AppTextStyles.caption.copyWith(color: Colors.white70, fontSize: 11),
                                      ),
                                      GestureDetector(
                                        onTap: _toggleSpeed,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.white24,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '${_playbackSpeed}x',
                                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Interactive Chapters List
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('Synchronized Chapters', style: AppTextStyles.h2.copyWith(fontSize: 16)),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: timestamps.length,
                  itemBuilder: (context, idx) {
                    final t = timestamps[idx];
                    final isCurrent = _activeChapterIndex == idx;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassContainer(
                        padding: const EdgeInsets.all(14),
                        borderRadius: 18,
                        onTap: () => _seekToChapter(idx),
                        surfaceColor: isCurrent ? FreshMint.bgSurfaceWarm : Colors.white,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: isCurrent ? FreshMint.accentDeep : FreshMint.bgSurfaceWarm,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                t['time'] ?? '00:00',
                                style: TextStyle(
                                  color: isCurrent ? Colors.white : FreshMint.accentDeepDark,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                t['title'] ?? 'Section',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                                  color: isCurrent ? FreshMint.accentDeepDark : FreshMint.textPrimary,
                                ),
                              ),
                            ),
                            Icon(
                              isCurrent ? Icons.volume_up_rounded : Icons.play_arrow_rounded,
                              color: isCurrent ? FreshMint.accentDeep : FreshMint.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
