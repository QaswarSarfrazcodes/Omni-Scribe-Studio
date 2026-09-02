import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:omni_studio/core/constants/app_theme.dart';
import 'package:omni_studio/core/widgets/app_pill_button.dart';
import 'package:omni_studio/features/generation/presentation/bloc/generation_bloc.dart';

class VideoTrimmerModal extends StatefulWidget {
  final String? initialVideoPath;
  final String? videoTitle;

  const VideoTrimmerModal({
    super.key,
    this.initialVideoPath,
    this.videoTitle,
  });

  @override
  State<VideoTrimmerModal> createState() => _VideoTrimmerModalState();
}

class _VideoTrimmerModalState extends State<VideoTrimmerModal> {
  String _selectedTone = 'Developer';
  double _startTrim = 0.0;
  double _endTrim = 1.0;
  bool _isPlaying = false;

  static const _tones = ['Developer', 'Casual', 'Executive'];

  String _formatTime(double ratio, int totalSeconds) {
    final secs = (ratio * totalSeconds).round();
    final mins = secs ~/ 60;
    final remainingSecs = secs % 60;
    return '${mins.toString().padLeft(2, '0')}:${remainingSecs.toString().padLeft(2, '0')}';
  }

  void _forgeContent() {
    final path = widget.initialVideoPath ?? 'recorded_media_sample.mp4';
    context.read<GenerationBloc>().add(
          GenerationStartedFromUpload(
            videoPath: path,
            tone: _selectedTone,
            startTrim: _startTrim,
            endTrim: _endTrim,
          ),
        );
    Navigator.pop(context);
    context.go('/processing/proj-new');
  }

  @override
  Widget build(BuildContext context) {
    const totalDurationSecs = 47;
    final startTimeStr = _formatTime(_startTrim, totalDurationSecs);
    final endTimeStr = _formatTime(_endTrim, totalDurationSecs);

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: FreshMint.dotInactive,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.videoTitle ?? 'Trim & Preview Media',
                    style: AppTextStyles.h2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: FreshMint.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // High-fidelity video preview canvas
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF10241C), Color(0xFF1C382C)],
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.movie_creation_outlined,
                              size: 54,
                              color: FreshMint.accentFill,
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _isPlaying = !_isPlaying),
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: FreshMint.accentFill,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: FreshMint.accentDeep.withValues(alpha: 0.3),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  color: FreshMint.accentDeepDark,
                                  size: 34,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 14,
                              bottom: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '$startTimeStr — $endTimeStr',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Duration Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Trim Boundaries', style: AppTextStyles.bodyMedium),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '$startTimeStr / $endTimeStr (0:${totalDurationSecs}s)',
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            color: FreshMint.accentDeep,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Dual Trim Handle Range Slider
                  RangeSlider(
                    values: RangeValues(_startTrim, _endTrim),
                    activeColor: FreshMint.accentDeep,
                    inactiveColor: FreshMint.inputBorder,
                    onChanged: (values) {
                      setState(() {
                        _startTrim = values.start;
                        _endTrim = values.end;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // Tone Selection Chips
                  Text('Select Tone of Voice', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: _tones.map((t) {
                      final selected = _selectedTone == t;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedTone = t),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected ? FreshMint.accentFill : FreshMint.bgChipUnselected,
                            borderRadius: BorderRadius.circular(20),
                            border: selected
                                ? Border.all(color: FreshMint.accentDeep, width: 1.2)
                                : null,
                          ),
                          child: Text(
                            t,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: 13,
                              color: selected ? FreshMint.accentDeepDark : FreshMint.textPrimary,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),

                  // Forge CTA Pill
                  AppPillButton(
                    label: '✨ Forge Content',
                    style: PillButtonStyle.luxury,
                    onPressed: _forgeContent,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
