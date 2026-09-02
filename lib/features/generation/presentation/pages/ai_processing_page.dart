import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:omni_studio/core/constants/app_theme.dart';
import 'package:omni_studio/core/widgets/app_ambient_background.dart';
import 'package:omni_studio/core/widgets/app_pill_button.dart';
import 'package:omni_studio/core/widgets/glass_container.dart';
import '../bloc/generation_bloc.dart';

class AiProcessingPage extends StatelessWidget {
  final String projectId;
  const AiProcessingPage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      body: AppAmbientBackground(
        variant: AmbientVariant.orb,
        child: SafeArea(
          child: BlocConsumer<GenerationBloc, GenerationState>(
            listener: (context, state) {
              if (state is GenerationSuccess) {
                context.go('/dashboard/${state.project.id}');
              }
            },
            builder: (context, state) {
              final isError = state is GenerationFailure;
              final errorMessage = state is GenerationFailure ? state.message : null;

              GenerationStage currentStage = GenerationStage.uploading;
              double progress = 0.20;
              String modelName = 'Gemini 2.0 Flash';

              if (state is GenerationInProgress) {
                currentStage = state.stage;
                progress = state.progress;
                modelName = state.activeModelName;
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  children: [
                    // Top navigation
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: FreshMint.textPrimary),
                          onPressed: () {
                            context.read<GenerationBloc>().add(const GenerationCancelled());
                            context.go('/studio');
                          },
                        ),
                        Expanded(
                          child: Text(
                            'AI Neural Synthesizer',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.h2.copyWith(fontSize: 17),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const Spacer(),

                    // Glowing Orbital Radar Animation
                    _OrbitalRadarPulsar(isError: isError, progress: progress),
                    const SizedBox(height: 24),

                    // Stage Title & Subtitle
                    Text(
                      isError ? (errorMessage ?? 'Synthesis Interrupted') : _stageTitle(currentStage),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: FreshMint.accentFill.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.auto_awesome_rounded, size: 12, color: FreshMint.accentDeepDark),
                              const SizedBox(width: 4),
                              Text(
                                'Engine: $modelName',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: FreshMint.accentDeepDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Progress Bar & Percentage
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: isError ? 1.0 : progress,
                              minHeight: 8,
                              backgroundColor: FreshMint.bgSurfaceWarm,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isError ? FreshMint.error : FreshMint.accentDeep,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isError ? 'Status: Error' : 'ETA: ~10-15 seconds',
                                style: AppTextStyles.caption.copyWith(fontSize: 11, color: FreshMint.textSecondary),
                              ),
                              Text(
                                '${(progress * 100).toInt()}%',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: isError ? FreshMint.error : FreshMint.accentDeep,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Glass Stage Progression Card
                    _StageGlassCard(currentStage: currentStage, failed: isError),
                    const Spacer(),

                    // Bottom actions
                    if (isError) ...[
                      AppPillButton(
                        label: 'Retry Generation',
                        icon: Icons.refresh_rounded,
                        style: PillButtonStyle.solid,
                        onPressed: () {
                          context.read<GenerationBloc>().add(const GenerationRetryRequested());
                        },
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      TextButton(
                        onPressed: () {
                          context.read<GenerationBloc>().add(const GenerationCancelled());
                          context.go('/studio');
                        },
                        child: Text(
                          'Cancel Processing',
                          style: AppTextStyles.caption.copyWith(
                            color: FreshMint.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _stageTitle(GenerationStage stage) {
    switch (stage) {
      case GenerationStage.uploading:
        return 'Ingesting Media Frames';
      case GenerationStage.analyzing:
        return 'Whisper Audio Transcription';
      case GenerationStage.writing:
        return 'Synthesizing Multimodal Suite';
      case GenerationStage.designingCover:
        return 'Rendering 4K Cover Art';
      case GenerationStage.done:
        return 'Finalizing Release Package';
    }
  }
}

class _OrbitalRadarPulsar extends StatefulWidget {
  final bool isError;
  final double progress;

  const _OrbitalRadarPulsar({required this.isError, required this.progress});

  @override
  State<_OrbitalRadarPulsar> createState() => _OrbitalRadarPulsarState();
}

class _OrbitalRadarPulsarState extends State<_OrbitalRadarPulsar> with SingleTickerProviderStateMixin {
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer orbital ring
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.isError
                      ? FreshMint.error.withValues(alpha: 0.3)
                      : FreshMint.accentDeep.withValues(alpha: 0.25),
                  width: 2,
                ),
              ),
            ),
            // Middle glowing wave
            Container(
              width: 105,
              height: 105,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    widget.isError
                        ? FreshMint.errorBg
                        : FreshMint.accentFill.withValues(alpha: 0.6),
                    FreshMint.bgPrimary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
            // Center nucleus icon
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: widget.isError
                    ? const LinearGradient(colors: [Color(0xFFFF7A7A), Color(0xFFFF4848)])
                    : FreshMint.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: (widget.isError ? FreshMint.error : FreshMint.accentDeep).withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                widget.isError ? Icons.error_outline_rounded : Icons.auto_awesome_rounded,
                color: widget.isError ? Colors.white : FreshMint.accentDeepDark,
                size: 32,
              ),
            ),
            // Rotating satellite particle
            if (!widget.isError)
              Transform.rotate(
                angle: _anim.value * 2 * math.pi,
                child: Transform.translate(
                  offset: const Offset(0, -68),
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: FreshMint.accentDeep,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: FreshMint.accentDeep,
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StageGlassCard extends StatelessWidget {
  final GenerationStage currentStage;
  final bool failed;

  const _StageGlassCard({required this.currentStage, required this.failed});

  @override
  Widget build(BuildContext context) {
    final stages = [
      {'title': 'Media Audio Extraction', 'stage': GenerationStage.uploading},
      {'title': 'Whisper Speech-to-Text', 'stage': GenerationStage.analyzing},
      {'title': 'Markdown & Social Synthesis', 'stage': GenerationStage.writing},
      {'title': 'Pollinations 4K Cover Art', 'stage': GenerationStage.designingCover},
    ];

    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 22,
      child: Column(
        children: stages.map((item) {
          final s = item['stage'] as GenerationStage;
          final title = item['title'] as String;

          final isDone = currentStage.index > s.index && !failed;
          final isCurrent = currentStage == s && !failed;
          final isFailed = failed && currentStage == s;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: isDone
                        ? FreshMint.accentDeep
                        : (isCurrent
                            ? FreshMint.accentFill
                            : (isFailed ? FreshMint.error : FreshMint.bgSurfaceWarm)),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : (isCurrent
                            ? const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(strokeWidth: 2, color: FreshMint.accentDeepDark),
                              )
                            : (isFailed
                                ? const Icon(Icons.close, size: 14, color: Colors.white)
                                : const SizedBox.shrink())),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 13,
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                      color: isDone || isCurrent
                          ? FreshMint.textPrimary
                          : FreshMint.textSecondary.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                if (isDone)
                  Text(
                    'Complete',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      color: FreshMint.accentDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
