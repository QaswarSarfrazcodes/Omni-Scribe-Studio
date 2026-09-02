import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/services/ai_model_config.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../injection_container.dart';
import '../../../generation/presentation/bloc/generation_bloc.dart';
import '../../../projects_history/presentation/bloc/projects_history_bloc.dart';
import '../../../trimmer/presentation/widgets/video_trimmer_modal.dart';

class StudioHomePage extends StatefulWidget {
  const StudioHomePage({super.key});

  @override
  State<StudioHomePage> createState() => _StudioHomePageState();
}

class _StudioHomePageState extends State<StudioHomePage> {
  final ImagePicker _imagePicker = ImagePicker();
  late String _selectedTone;
  late String _selectedModelId;

  @override
  void initState() {
    super.initState();
    _selectedTone = sl<StorageService>().defaultTone;
    _selectedModelId = sl<StorageService>().selectedModelId;
  }

  void _showModelPickerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: FreshMint.bgSurfaceWarm,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.psychology_rounded, color: FreshMint.accentDeep, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Text('Select AI Engine', style: AppTextStyles.h2),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: FreshMint.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Choose the multimodal model to synthesize your video into written releases.',
              style: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
            ),
            const SizedBox(height: 16),
            ...AIModelRegistry.availableModels.map((model) {
              final isSelected = _selectedModelId == model.id;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: isSelected ? FreshMint.bgSurfaceWarm : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected ? FreshMint.accentDeep : FreshMint.inputBorder.withValues(alpha: 0.5),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: model.accentColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(model.icon, color: model.accentColor, size: 22),
                    ),
                    title: Row(
                      children: [
                        Flexible(
                          child: Text(
                            model.displayName,
                            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: FreshMint.accentFill.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            model.speedTag,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: FreshMint.accentDeepDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        model.description,
                        style: AppTextStyles.caption.copyWith(fontSize: 12, color: FreshMint.textSecondary),
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded, color: FreshMint.accentDeep, size: 24)
                        : null,
                    onTap: () {
                      setState(() => _selectedModelId = model.id);
                      sl<StorageService>().setSelectedModelId(model.id);
                      Navigator.pop(context);
                    },
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> _recordVideo(BuildContext context) async {
    try {
      final file = await _imagePicker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(seconds: 60),
      );
      if (file != null && context.mounted) {
        _openTrimmer(context, filePath: file.path, title: 'Recorded Studio Video');
      }
    } catch (_) {
      if (context.mounted) {
        _openTrimmer(context, filePath: 'camera_recording.mp4', title: 'Studio Camera Recording');
      }
    }
  }

  Future<void> _uploadFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty && context.mounted) {
        final file = result.files.first;
        _openTrimmer(context, filePath: file.path ?? 'uploaded_video.mp4', title: file.name);
      }
    } catch (_) {
      if (context.mounted) {
        _openTrimmer(context, filePath: 'uploaded_media.mp4', title: 'Uploaded Media');
      }
    }
  }

  void _openTrimmer(BuildContext context, {String? filePath, String? title}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VideoTrimmerModal(
        initialVideoPath: filePath,
        videoTitle: title,
      ),
    );
  }

  void _showUrlInputDialog(BuildContext context) {
    final ctrl = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: FreshMint.bgSurfaceWarm,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  AppAssets.youtube,
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.link_rounded, color: FreshMint.accentDeep, size: 20),
                ),
              ),
              const SizedBox(width: 10),
              Text('Import Video URL', style: AppTextStyles.h2),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Paste any YouTube or TikTok video link to transcribe and generate drafts automatically with ${_getActiveModel().displayName}.',
                style: AppTextStyles.body.copyWith(color: FreshMint.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: ctrl,
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  hintText: 'https://youtube.com/watch?v=...',
                  hintStyle: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
                  filled: true,
                  fillColor: FreshMint.bgSurfaceWarm,
                  errorText: errorText,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: AppTextStyles.body.copyWith(color: FreshMint.textSecondary)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: FreshMint.accentDeep,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              onPressed: () {
                final url = ctrl.text.trim();
                if (url.isEmpty || (!url.startsWith('http://') && !url.startsWith('https://'))) {
                  setDialogState(() {
                    errorText = "Please enter a valid YouTube or video URL";
                  });
                  return;
                }
                Navigator.pop(ctx);
                context.read<GenerationBloc>().add(
                      GenerationStartedFromUrl(
                        videoUrl: url,
                        tone: _selectedTone,
                        modelId: _selectedModelId,
                      ),
                    );
                context.go('/processing/yt-import');
              },
              child: const Text('Start AI Pipeline', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  AIModelOption _getActiveModel() => AIModelRegistry.findById(_selectedModelId);

  @override
  Widget build(BuildContext context) {
    final activeModel = _getActiveModel();

    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: AppAmbientBackground(
        variant: AmbientVariant.mesh,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [
              // Top Glass Bar: App Brand + Model Picker Chip + Notifications + Profile
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'OmniScribe Studio',
                                style: AppTextStyles.h1.copyWith(fontSize: 22),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.auto_awesome_rounded, color: FreshMint.accentDeep, size: 18),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Turn video into omnichannel content',
                          style: AppTextStyles.caption,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Notification Bell with unread indicator
                      IconButton(
                        icon: Stack(
                          children: [
                            const Icon(Icons.notifications_none_rounded, color: FreshMint.textPrimary, size: 24),
                            Positioned(
                              top: 2,
                              right: 2,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: FreshMint.accentDeep,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                        onPressed: () => context.go('/notifications'),
                      ),
                      const SizedBox(width: 4),
                      // Profile Avatar
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => context.go('/profile'),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: FreshMint.accentDeep, width: 1.5),
                          ),
                          child: const CircleAvatar(
                            radius: 16,
                            backgroundColor: FreshMint.bgSurfaceWarm,
                            child: Icon(Icons.person, size: 16, color: FreshMint.accentDeep),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Active AI Model Glass Card & Quick Switcher
              GlassContainer(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                borderRadius: 20,
                onTap: () => _showModelPickerSheet(context),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: activeModel.accentColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(activeModel.icon, color: activeModel.accentColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  activeModel.displayName,
                                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: FreshMint.accentFill,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  activeModel.speedTag,
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: FreshMint.accentDeepDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tap to switch AI engine (Built-in Groq key active)',
                            style: AppTextStyles.caption.copyWith(fontSize: 11, color: FreshMint.textSecondary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded, color: FreshMint.accentDeep, size: 22),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Tone Selector Horizontal Carousel
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Voice Tone', style: AppTextStyles.h2.copyWith(fontSize: 16)),
                  Text(
                    _selectedTone,
                    style: AppTextStyles.caption.copyWith(
                      color: FreshMint.accentDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _toneChip('Developer', '💻', isSelected: _selectedTone == 'Developer'),
                    _toneChip('Executive', '👔', isSelected: _selectedTone == 'Executive'),
                    _toneChip('Casual', '✨', isSelected: _selectedTone == 'Casual'),
                    _toneChip('Viral Thread', '🚀', isSelected: _selectedTone == 'Viral Thread'),
                    _toneChip('Academic', '🎓', isSelected: _selectedTone == 'Academic'),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Creation Section Title
              Text('Create New Release', style: AppTextStyles.h2),
              const SizedBox(height: 14),

              // 4 High-Fidelity Glass Action Cards (2x2 Grid)
              Row(
                children: [
                  Expanded(
                    child: _CreationGlassTile(
                      imagePath: AppAssets.videoIcon,
                      icon: Icons.videocam_rounded,
                      title: 'Studio Camera',
                      subtitle: 'Live recording with auto-trim',
                      iconGradient: const LinearGradient(
                        colors: [Color(0xFFFFD572), Color(0xFFF9A825)],
                      ),
                      onTap: () => _recordVideo(context),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _CreationGlassTile(
                      imagePath: AppAssets.videoUpload,
                      icon: Icons.file_upload_rounded,
                      title: 'Upload Media',
                      subtitle: 'MP4, MOV or audio file',
                      iconGradient: FreshMint.primaryGradient,
                      onTap: () => _uploadFile(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _CreationGlassTile(
                      imagePath: AppAssets.youtube,
                      icon: Icons.smart_display_rounded,
                      title: 'Paste URL',
                      subtitle: 'YouTube or TikTok link',
                      iconGradient: const LinearGradient(
                        colors: [Color(0xFFFF7A7A), Color(0xFFFF4848)],
                      ),
                      onTap: () => _showUrlInputDialog(context),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _CreationGlassTile(
                      imagePath: AppAssets.voiceMemo,
                      icon: Icons.mic_rounded,
                      title: 'Voice Talk',
                      subtitle: 'Record instant talk & notes',
                      iconGradient: const LinearGradient(
                        colors: [Color(0xFF7CE8FE), Color(0xFF4AC2F5)],
                      ),
                      onTap: () => _openTrimmer(context, filePath: 'voice_memo.m4a', title: 'Voice Memo Recording'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // Recent Studio Projects Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Projects', style: AppTextStyles.h2),
                  TextButton(
                    onPressed: () => context.go('/history'),
                    child: Text(
                      'View All',
                      style: AppTextStyles.caption.copyWith(
                        color: FreshMint.accentDeep,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Recent Projects dynamically loaded from ProjectsHistoryBloc
              BlocBuilder<ProjectsHistoryBloc, ProjectsHistoryState>(
                builder: (context, state) {
                  if (state is ProjectsHistoryLoaded) {
                    if (state.projects.isEmpty) {
                      return GlassContainer(
                        padding: const EdgeInsets.all(24),
                        borderRadius: 20,
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(Icons.movie_creation_outlined, size: 36, color: FreshMint.textSecondary),
                              const SizedBox(height: 8),
                              Text('No projects yet — forge your first release above', style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: state.projects.take(4).map((p) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _RecentProjectCard(
                            id: p.id,
                            title: p.title,
                            duration: p.durationFormatted,
                            timeAgo: p.timeAgo,
                            status: p.status == 'failed'
                                ? ProjectStatus.failed
                                : (p.status == 'processing' ? ProjectStatus.processing : ProjectStatus.completed),
                            blogWords: p.wordCount,
                          ),
                        );
                      }).toList(),
                    );
                  }
                  return const Column(
                    children: [
                      _RecentProjectCard(
                        id: 'demo-1',
                        title: 'Building Modern AI Agent Systems in 2026',
                        duration: '4:30',
                        timeAgo: '2 hours ago',
                        status: ProjectStatus.completed,
                        blogWords: '1,240 words',
                      ),
                      SizedBox(height: 12),
                      _RecentProjectCard(
                        id: 'demo-2',
                        title: 'Microservices vs Monolith in 2026',
                        duration: '12:15',
                        timeAgo: 'Yesterday',
                        status: ProjectStatus.completed,
                        blogWords: '2,180 words',
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toneChip(String label, String emoji, {required bool isSelected}) {
    return GestureDetector(
      onTap: () {
        setState(() => _selectedTone = label);
        sl<StorageService>().setDefaultTone(label);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? FreshMint.accentDeep : Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? FreshMint.accentDeep : FreshMint.inputBorder,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: FreshMint.accentDeep.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: isSelected ? Colors.white : FreshMint.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreationGlassTile extends StatelessWidget {
  final IconData? icon;
  final String? imagePath;
  final String title;
  final String subtitle;
  final Gradient iconGradient;
  final VoidCallback onTap;

  const _CreationGlassTile({
    this.icon,
    this.imagePath,
    required this.title,
    required this.subtitle,
    required this.iconGradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: 22,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: iconGradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(9),
            child: Center(
              child: imagePath != null
                  ? Image.asset(
                      imagePath!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(
                        icon ?? Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    )
                  : Icon(icon ?? Icons.auto_awesome_rounded, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTextStyles.caption.copyWith(
              color: FreshMint.textSecondary,
              fontSize: 11,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _RecentProjectCard extends StatelessWidget {
  final String id;
  final String title;
  final String duration;
  final String timeAgo;
  final ProjectStatus status;
  final String blogWords;

  const _RecentProjectCard({
    required this.id,
    required this.title,
    required this.duration,
    required this.timeAgo,
    required this.status,
    required this.blogWords,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      onTap: () {
        if (status == ProjectStatus.completed) {
          context.go('/dashboard/$id');
        } else if (status == ProjectStatus.processing) {
          context.go('/processing/$id');
        } else {
          context.go('/project/$id?failed=true');
        }
      },
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: FreshMint.bgSurfaceWarm,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Image.asset(
              AppAssets.videoIcon,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(Icons.movie_filter_rounded, color: FreshMint.accentDeep, size: 24),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '$duration • $timeAgo • $blogWords',
                  style: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(status: status),
        ],
      ),
    );
  }
}
