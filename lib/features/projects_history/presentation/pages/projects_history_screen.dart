import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../generation/domain/entities/generation_entity.dart';
import '../bloc/projects_history_bloc.dart';

class ProjectsHistoryScreen extends StatefulWidget {
  const ProjectsHistoryScreen({super.key});

  @override
  State<ProjectsHistoryScreen> createState() => _ProjectsHistoryScreenState();
}

class _ProjectsHistoryScreenState extends State<ProjectsHistoryScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProjectsHistoryBloc>().add(const ProjectsHistoryFetchRequested());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Filter by Date', style: AppTextStyles.h2),
                IconButton(
                  icon: const Icon(Icons.close, color: FreshMint.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ListTile(
              title: const Text('All Time'),
              leading: const Icon(Icons.calendar_today_rounded, color: FreshMint.accentDeep),
              onTap: () {
                context.read<ProjectsHistoryBloc>().add(const ProjectsHistorySearchQueryChanged(''));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Recent Hours'),
              leading: const Icon(Icons.history_rounded, color: FreshMint.accentDeep),
              onTap: () {
                context.read<ProjectsHistoryBloc>().add(const ProjectsHistorySearchQueryChanged('hours'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: AppAmbientBackground(
        variant: AmbientVariant.glowTop,
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: FreshMint.textPrimary),
                      onPressed: () => context.go('/studio'),
                    ),
                    Expanded(
                      child: Text(
                        'Projects Vault',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.h2.copyWith(fontSize: 18),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.tune_rounded, color: FreshMint.accentDeep),
                      onPressed: () => _showFilterSheet(context),
                    ),
                  ],
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.90),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: FreshMint.inputBorder),
                    boxShadow: const [
                      BoxShadow(
                        color: FreshMint.shadow,
                        blurRadius: 12,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: FreshMint.accentDeep, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          style: AppTextStyles.body,
                          onChanged: (val) {
                            context.read<ProjectsHistoryBloc>().add(ProjectsHistorySearchQueryChanged(val));
                          },
                          decoration: InputDecoration(
                            hintText: 'Search generated drafts, topics, or models...',
                            hintStyle: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      if (_searchCtrl.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 18, color: FreshMint.textSecondary),
                          onPressed: () {
                            _searchCtrl.clear();
                            context.read<ProjectsHistoryBloc>().add(const ProjectsHistorySearchQueryChanged(''));
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Projects List
              Expanded(
                child: BlocBuilder<ProjectsHistoryBloc, ProjectsHistoryState>(
                  builder: (context, state) {
                    if (state is ProjectsHistoryLoading) {
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: 4,
                        itemBuilder: (context, _) => const ProjectCardShimmer(),
                      );
                    }

                    if (state is ProjectsHistoryLoaded) {
                      if (state.projects.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off_rounded, size: 48, color: FreshMint.textSecondary),
                              const SizedBox(height: 12),
                              Text('No matching projects found', style: AppTextStyles.bodyMedium),
                              const SizedBox(height: 4),
                              Text('Try a different search query or tone', style: AppTextStyles.caption),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        itemCount: state.projects.length,
                        itemBuilder: (context, idx) {
                          final p = state.projects[idx];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _VaultProjectGlassCard(project: p),
                          );
                        },
                      );
                    }

                    return const Center(child: Text('Unable to load project history'));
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

class _VaultProjectGlassCard extends StatelessWidget {
  final GenerationEntity project;

  const _VaultProjectGlassCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final status = project.status == 'failed'
        ? ProjectStatus.failed
        : (project.status == 'processing' ? ProjectStatus.processing : ProjectStatus.completed);

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      onTap: () {
        if (status == ProjectStatus.completed) {
          context.go('/dashboard/${project.id}');
        } else if (status == ProjectStatus.processing) {
          context.go('/processing/${project.id}');
        } else {
          context.go('/project/${project.id}?failed=true');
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
                  project.title,
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${project.durationFormatted} • ${project.timeAgo} • ${project.wordCount}',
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
