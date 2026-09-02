import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../generation/presentation/bloc/generation_bloc.dart';

class ProjectDetailScreen extends StatefulWidget {
  final String projectId;
  final bool isFailed;

  const ProjectDetailScreen({
    super.key,
    required this.projectId,
    this.isFailed = false,
  });

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  @override
  void initState() {
    super.initState();
    if (!widget.isFailed) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) context.go('/dashboard/${widget.projectId}');
      });
    }
  }

  void _regenerate() {
    context.read<GenerationBloc>().add(
          GenerationStartedFromUrl(
            videoUrl: 'https://sample-videos.com/${widget.projectId}.mp4',
            tone: 'Developer',
          ),
        );
    context.go('/processing/${widget.projectId}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: FreshMint.textPrimary),
          onPressed: () => context.go('/history'),
        ),
        title: Text('Project Details', style: AppTextStyles.h2),
      ),
      body: Center(
        child: widget.isFailed
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: FreshMint.errorBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.error_outline_rounded, size: 36, color: FreshMint.error),
                    ),
                    const SizedBox(height: 20),
                    Text('Generation Failed', style: AppTextStyles.h1),
                    const SizedBox(height: 8),
                    Text(
                      'The video processing pipeline encountered an unexpected codec or timeout error.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(color: FreshMint.textSecondary),
                    ),
                    const SizedBox(height: 28),
                    AppPillButton(
                      label: 'Regenerate Project',
                      icon: Icons.refresh_rounded,
                      style: PillButtonStyle.solid,
                      onPressed: _regenerate,
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: FreshMint.accentDeep,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Loading project assets...', style: AppTextStyles.bodyMedium),
                ],
              ),
      ),
    );
  }
}
