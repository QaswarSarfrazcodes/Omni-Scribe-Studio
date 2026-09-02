import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/markdown_code_builder.dart';
import '../../../../injection_container.dart';
import '../../../generation/domain/entities/generation_entity.dart';
import '../../../generation/domain/repositories/generation_repository.dart';
import '../../../refiner_chat/presentation/widgets/refiner_chat_sheet.dart';

enum DashboardTab { blog, linkedin, twitter, chapters, coverStudio }

class ContentDashboardPage extends StatefulWidget {
  final String projectId;
  const ContentDashboardPage({super.key, required this.projectId});

  @override
  State<ContentDashboardPage> createState() => _ContentDashboardPageState();
}

class _ContentDashboardPageState extends State<ContentDashboardPage> {
  DashboardTab _currentTab = DashboardTab.blog;
  late GenerationEntity _project;
  bool _isLoading = true;
  bool _isRegeneratingCover = false;
  String _selectedArtStyle = 'Cinematic';

  @override
  void initState() {
    super.initState();
    _loadProject();
  }

  Future<void> _loadProject() async {
    final repo = sl<GenerationRepository>();
    final project = await repo.getProjectById(widget.projectId);
    if (project != null && mounted) {
      setState(() {
        _project = project;
        _isLoading = false;
      });
    }
  }

  Future<void> _regenerateCover({String? style}) async {
    final activeStyle = style ?? _selectedArtStyle;
    setState(() => _isRegeneratingCover = true);
    try {
      final repo = sl<GenerationRepository>();
      final newUrl = await repo.regenerateCoverImage(
        imagePrompt: _project.imagePrompt,
        style: activeStyle,
      );
      if (mounted) {
        setState(() {
          _project = _project.copyWith(coverImageUrl: newUrl);
          _isRegeneratingCover = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✨ 4K Cover Art regenerated in $activeStyle aesthetic!'),
            backgroundColor: FreshMint.accentDeep,
          ),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _isRegeneratingCover = false);
    }
  }

  void _openRefinerSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RefinerChatSheet(
        projectId: widget.projectId,
        onAccepted: (newContent) {
          setState(() {
            if (_currentTab == DashboardTab.blog) {
              _project = _project.copyWith(blogMarkdown: newContent);
            } else if (_currentTab == DashboardTab.linkedin) {
              _project = _project.copyWith(linkedinPost: newContent);
            } else if (_currentTab == DashboardTab.twitter) {
              _project = _project.copyWith(twitterThread: newContent.split('\n\n'));
            }
          });
        },
      ),
    );
  }

  void _copyToClipboard(String text, {String label = 'draft'}) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $label to clipboard!'),
        backgroundColor: FreshMint.accentDeep,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareContent() {
    String contentToShare;
    switch (_currentTab) {
      case DashboardTab.blog:
        contentToShare = _project.blogMarkdown;
        break;
      case DashboardTab.linkedin:
        contentToShare = _project.linkedinPost;
        break;
      case DashboardTab.twitter:
        contentToShare = _project.twitterThread.join('\n\n---\n\n');
        break;
      case DashboardTab.chapters:
        contentToShare = _project.timestamps.map((t) => '${t['time']} - ${t['title']}').join('\n');
        break;
      case DashboardTab.coverStudio:
        contentToShare = _project.coverImageUrl;
        break;
    }
    Share.share(contentToShare, subject: _project.title);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: FreshMint.bgPrimary,
        body: Center(
          child: CircularProgressIndicator(color: FreshMint.accentDeep),
        ),
      );
    }

    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [
            BoxShadow(
              color: FreshMint.accentDeep.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          backgroundColor: FreshMint.accentFill,
          foregroundColor: FreshMint.accentDeepDark,
          elevation: 0,
          highlightElevation: 0,
          onPressed: _openRefinerSheet,
          icon: Image.asset(
            AppAssets.aiChatbot,
            width: 22,
            height: 22,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(Icons.auto_awesome_rounded, size: 20, color: FreshMint.accentDeepDark),
          ),
          label: Text(
            'Refine with AI',
            style: AppTextStyles.button.copyWith(
              color: FreshMint.accentDeepDark,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      body: AppAmbientBackground(
        variant: AmbientVariant.glowTop,
        child: SafeArea(
          child: Column(
            children: [
              // Top Action Glass Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: FreshMint.textPrimary),
                      onPressed: () => context.go('/studio'),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _project.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.h2.copyWith(fontSize: 16),
                          ),
                          Text(
                            'Tone: ${_project.tone} • ${_project.wordCount}',
                            style: AppTextStyles.caption.copyWith(fontSize: 11, color: FreshMint.accentDeep),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.play_circle_filled_rounded, color: FreshMint.accentDeep, size: 26),
                      tooltip: 'Synchronized Player',
                      onPressed: () => context.go('/player/${_project.id}'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share_rounded, color: FreshMint.textPrimary, size: 22),
                      tooltip: 'Share Release',
                      onPressed: _shareContent,
                    ),
                  ],
                ),
              ),

              // 5 Tabs Horizontal Switcher
              Container(
                height: 44,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _tabPill(DashboardTab.blog, 'Blog Post', icon: Icons.edit_document, imagePath: AppAssets.blogIcon),
                    _tabPill(DashboardTab.linkedin, 'LinkedIn Post', icon: Icons.business_center_rounded, imagePath: AppAssets.linkedinIcon),
                    _tabPill(DashboardTab.twitter, 'X Thread', icon: Icons.tag_rounded),
                    _tabPill(DashboardTab.chapters, 'Timestamps', icon: Icons.list_alt_rounded),
                    _tabPill(DashboardTab.coverStudio, '4K Cover Studio', icon: Icons.image_rounded),
                  ],
                ),
              ),

              // Content View
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  child: _buildActiveTabContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabPill(DashboardTab tab, String title, {IconData? icon, String? imagePath}) {
    final isSelected = _currentTab == tab;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = tab),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? FreshMint.accentDeep : Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? FreshMint.accentDeep : FreshMint.inputBorder,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: FreshMint.accentDeep.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imagePath != null)
              Image.asset(
                imagePath,
                width: 16,
                height: 16,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  icon ?? Icons.circle,
                  size: 16,
                  color: isSelected ? Colors.white : FreshMint.textPrimary,
                ),
              )
            else
              Icon(icon ?? Icons.circle, size: 16, color: isSelected ? Colors.white : FreshMint.textPrimary),
            const SizedBox(width: 6),
            Text(
              title,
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

  Widget _buildActiveTabContent() {
    switch (_currentTab) {
      case DashboardTab.blog:
        return _buildBlogTab();
      case DashboardTab.linkedin:
        return _buildLinkedInTab();
      case DashboardTab.twitter:
        return _buildTwitterTab();
      case DashboardTab.chapters:
        return _buildChaptersTab();
      case DashboardTab.coverStudio:
        return _buildCoverStudioTab();
    }
  }

  Widget _buildBlogTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: 18,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset(
                    AppAssets.blogIcon,
                    width: 18,
                    height: 18,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(Icons.menu_book_rounded, color: FreshMint.accentDeep, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Markdown Blog Article',
                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: FreshMint.bgSurfaceWarm,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onPressed: () => _copyToClipboard(_project.blogMarkdown, label: 'Markdown Blog'),
                icon: const Icon(Icons.copy_rounded, size: 14, color: FreshMint.accentDeep),
                label: Text(
                  'Copy Markdown',
                  style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassContainer(
          padding: const EdgeInsets.all(20),
          borderRadius: 22,
          child: MarkdownBody(
            data: _project.blogMarkdown,
            selectable: true,
            builders: {
              'code': CodeElementBuilder(context),
            },
            styleSheet: MarkdownStyleSheet(
              p: AppTextStyles.body.copyWith(fontSize: 14, height: 1.6),
              h1: AppTextStyles.h1.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
              h2: AppTextStyles.h2.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
              h3: AppTextStyles.h2.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
              blockquote: AppTextStyles.body.copyWith(color: FreshMint.accentDeepDark, fontStyle: FontStyle.italic),
              blockquoteDecoration: BoxDecoration(
                color: FreshMint.bgSurfaceWarm,
                borderRadius: BorderRadius.circular(12),
                border: const Border(left: BorderSide(color: FreshMint.accentDeep, width: 4)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLinkedInTab() {
    final charCount = _project.linkedinPost.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: 18,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset(
                    AppAssets.linkedinIcon,
                    width: 18,
                    height: 18,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(Icons.groups_rounded, color: FreshMint.accentDeep, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'LinkedIn Viral Hook ($charCount / 3000 chars)',
                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ],
              ),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: FreshMint.bgSurfaceWarm,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onPressed: () => _copyToClipboard(_project.linkedinPost, label: 'LinkedIn Post'),
                icon: const Icon(Icons.copy_rounded, size: 14, color: FreshMint.accentDeep),
                label: Text(
                  'Copy Post',
                  style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassContainer(
          padding: const EdgeInsets.all(20),
          borderRadius: 22,
          child: SelectableText(
            _project.linkedinPost,
            style: AppTextStyles.body.copyWith(fontSize: 14, height: 1.6),
          ),
        ),
      ],
    );
  }

  Widget _buildTwitterTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: 18,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.tag_rounded, color: FreshMint.accentDeep, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Twitter / X Thread (${_project.twitterThread.length} Tweets)',
                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: FreshMint.bgSurfaceWarm,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onPressed: () => _copyToClipboard(_project.twitterThread.join('\n\n---\n\n'), label: 'Full Thread'),
                icon: const Icon(Icons.copy_rounded, size: 14, color: FreshMint.accentDeep),
                label: Text(
                  'Copy All',
                  style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ..._project.twitterThread.asMap().entries.map((entry) {
          final idx = entry.key + 1;
          final tweet = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassContainer(
              padding: const EdgeInsets.all(18),
              borderRadius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: FreshMint.bgSurfaceWarm,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Tweet $idx / ${_project.twitterThread.length}',
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: FreshMint.accentDeep,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, size: 16, color: FreshMint.textSecondary),
                        onPressed: () => _copyToClipboard(tweet, label: 'Tweet $idx'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    tweet,
                    style: AppTextStyles.body.copyWith(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildChaptersTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: 18,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.schedule_rounded, color: FreshMint.accentDeep, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'YouTube Chapter Markers',
                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: FreshMint.bgSurfaceWarm,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onPressed: () {
                  final formatted = _project.timestamps.map((t) => '${t['time']} - ${t['title']}').join('\n');
                  _copyToClipboard(formatted, label: 'YouTube Chapters');
                },
                icon: const Icon(Icons.copy_rounded, size: 14, color: FreshMint.accentDeep),
                label: Text(
                  'Copy Timestamps',
                  style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassContainer(
          padding: const EdgeInsets.all(16),
          borderRadius: 22,
          child: Column(
            children: _project.timestamps.map((t) {
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                leading: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: FreshMint.accentDeep,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    t['time'] ?? '00:00',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                title: Text(
                  t['title'] ?? 'Section',
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.play_arrow_rounded, color: FreshMint.accentDeep),
                onTap: () => context.go('/player/${_project.id}'),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCoverStudioTab() {
    final styles = ['Cinematic', 'Cyberpunk', 'Minimal 3D', 'Watercolor', 'Editorial'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4K Cover Art Image Card with Live Shimmer & Fallback
        GlassContainer(
          padding: const EdgeInsets.all(12),
          borderRadius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: _project.coverImageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: FreshMint.bgSurfaceWarm,
                          child: const Center(
                            child: CircularProgressIndicator(color: FreshMint.accentDeep),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          decoration: const BoxDecoration(
                            gradient: FreshMint.primaryGradient,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.auto_awesome, color: FreshMint.accentDeepDark, size: 36),
                                const SizedBox(height: 8),
                                Text(
                                  '4K AI Studio Render',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: FreshMint.accentDeepDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_isRegeneratingCover)
                        Container(
                          color: Colors.black.withValues(alpha: 0.5),
                          child: const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(color: Colors.white),
                                SizedBox(height: 12),
                                Text(
                                  'Rendering 4K Cover...',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  'Prompt: "${_project.imagePrompt}"',
                  style: AppTextStyles.caption.copyWith(
                    fontStyle: FontStyle.italic,
                    color: FreshMint.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Style Selector Chips
        Text('Art Style Preset', style: AppTextStyles.h2.copyWith(fontSize: 16)),
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: styles.map((s) {
              final isSelected = _selectedArtStyle == s;
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedArtStyle = s);
                  _regenerateCover(style: s);
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? FreshMint.accentDeep : Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? FreshMint.accentDeep : FreshMint.inputBorder,
                    ),
                  ),
                  child: Text(
                    s,
                    style: AppTextStyles.caption.copyWith(
                      color: isSelected ? Colors.white : FreshMint.textPrimary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),

        // Regenerate Button
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: FreshMint.accentDeep,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _isRegeneratingCover ? null : () => _regenerateCover(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Regenerate 4K Cover Art', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
