import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_theme.dart';
import '../bloc/refiner_bloc.dart';

class RefinerChatSheet extends StatefulWidget {
  final String projectId;
  final ValueChanged<String>? onAccepted;

  const RefinerChatSheet({
    super.key,
    this.projectId = 'demo-1',
    this.onAccepted,
  });

  @override
  State<RefinerChatSheet> createState() => _RefinerChatSheetState();
}

class _RefinerChatSheetState extends State<RefinerChatSheet> {
  final _inputCtrl = TextEditingController();

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _send(String target, [String? presetText]) {
    final text = presetText ?? _inputCtrl.text.trim();
    if (text.isEmpty) return;

    context.read<RefinerBloc>().add(
          RefinerPromptSubmitted(
            projectId: widget.projectId,
            userPrompt: text,
          ),
        );
    if (presetText == null) {
      _inputCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final quickPrompts = [
      'Make it punchier & concise',
      'Add executable code example',
      'Make it viral with emojis',
      'Add key FAQ section',
      'Translate to Spanish',
    ];

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: FreshMint.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: BlocBuilder<RefinerBloc, RefinerState>(
        builder: (context, state) {
          String activeTarget = 'Blog';
          List<RefinerChatMessage> messages = [];
          bool isLoading = false;

          if (state is RefinerInitial) {
            activeTarget = state.target;
            messages = state.messages;
          } else if (state is RefinerLoading) {
            activeTarget = state.target;
            messages = state.messages;
            isLoading = true;
          } else if (state is RefinerSuccess) {
            activeTarget = state.target;
            messages = state.messages;
          }

          return Column(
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
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            gradient: FreshMint.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            AppAssets.aiChatbot,
                            width: 22,
                            height: 22,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.auto_awesome_rounded,
                              color: FreshMint.accentDeepDark,
                              size: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text('AI Draft Refiner', style: AppTextStyles.h2),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: FreshMint.textSecondary),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
              // Target Chip selection
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _targetChip('Blog', activeTarget, imagePath: AppAssets.blogIcon, icon: Icons.edit_note_rounded),
                    const SizedBox(width: 8),
                    _targetChip('LinkedIn', activeTarget, imagePath: AppAssets.linkedinIcon, icon: Icons.groups_rounded),
                    const SizedBox(width: 8),
                    _targetChip('Twitter', activeTarget, icon: Icons.tag_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Quick Prompts Horizontal Scroll
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: quickPrompts.map((p) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(
                          p,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            color: FreshMint.accentDeep,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: FreshMint.bgSurfaceWarm,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        onPressed: () => _send(activeTarget, p),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),

              // Chat history scroll area
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: messages.length + (isLoading ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i == messages.length && isLoading) {
                      return _typingBubble();
                    }
                    return _bubble(messages[i]);
                  },
                ),
              ),

              // Bottom Input Bar
              Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).viewInsets.bottom + 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        style: AppTextStyles.body,
                        onSubmitted: (_) => _send(activeTarget),
                        decoration: InputDecoration(
                          hintText: 'Ask AI to shorten, add code, or change tone...',
                          hintStyle: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
                          filled: true,
                          fillColor: FreshMint.bgSurfaceWarm,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        gradient: FreshMint.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: FreshMint.shadow,
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_upward_rounded, color: FreshMint.accentDeepDark, size: 22),
                        onPressed: () => _send(activeTarget),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _targetChip(String label, String currentTarget, {IconData? icon, String? imagePath}) {
    final selected = currentTarget.toLowerCase() == label.toLowerCase();
    return GestureDetector(
      onTap: () {
        context.read<RefinerBloc>().add(RefinerTargetChanged(label));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? FreshMint.accentFill : FreshMint.bgChipUnselected,
          borderRadius: BorderRadius.circular(20),
          border: selected ? Border.all(color: FreshMint.accentDeep, width: 1.2) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imagePath != null) ...[
              Image.asset(
                imagePath,
                width: 14,
                height: 14,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  icon ?? Icons.circle,
                  size: 14,
                  color: selected ? FreshMint.accentDeepDark : FreshMint.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
            ] else if (icon != null) ...[
              Icon(icon, size: 14, color: selected ? FreshMint.accentDeepDark : FreshMint.textPrimary),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? FreshMint.accentDeepDark : FreshMint.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: FreshMint.bgSurfaceWarm,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: FreshMint.accentDeep),
            ),
            const SizedBox(width: 10),
            Text(
              'AI Engine applying revision...',
              style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(RefinerChatMessage m) {
    if (m.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          constraints: const BoxConstraints(maxWidth: 270),
          decoration: BoxDecoration(
            color: FreshMint.accentFill,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: FreshMint.shadow,
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            m.text,
            style: AppTextStyles.bodyMedium.copyWith(color: FreshMint.accentDeepDark),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: FreshMint.inputBorder),
          boxShadow: const [
            BoxShadow(
              color: FreshMint.shadow,
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(m.text, style: AppTextStyles.body.copyWith(fontSize: 13.5, height: 1.4)),
            if (m.criticNotes != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: FreshMint.bgSurfaceWarm,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '💡 ${m.criticNotes!}',
                  style: AppTextStyles.caption.copyWith(fontSize: 11, color: FreshMint.accentDeep),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                _pillAction(
                  'Accept Revision',
                  Icons.check_rounded,
                  FreshMint.success,
                  filled: true,
                  onTap: () {
                    if (widget.onAccepted != null) {
                      widget.onAccepted!(m.text);
                    }
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✨ Content updated with AI revision!'),
                        backgroundColor: FreshMint.accentDeep,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                _pillAction(
                  'Discard',
                  Icons.close_rounded,
                  FreshMint.textSecondary,
                  filled: false,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Suggestion discarded'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillAction(
    String label,
    IconData icon,
    Color color, {
    required bool filled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: filled ? color : Colors.white,
          border: filled ? null : Border.all(color: FreshMint.inputBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: filled ? Colors.white : color),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: filled ? Colors.white : FreshMint.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
