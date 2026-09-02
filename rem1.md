# rem1.md — OmniScribe Studio
### Flutter Code for 4 Remaining Screens: AI Refiner Chat, Projects History, Pro Upgrade, Referral & Invite

Pixel-matched to the mockup screenshots + exact copy/data you provided. Uses the same
`AppColors` / `AppTextStyles` / `AppPillButton` / `AppCard` / `AppBottomNav` design system
established in `allscreenscode.md` — import paths assume this file's widgets live under
`lib/features/<feature>/presentation/pages/` and `.../widgets/` per `trd.md`.

---

## 1. AI Refiner Chat Modal (`lib/features/refiner_chat/presentation/widgets/refiner_chat_sheet.dart`)

Exact copy from mockup: target chips **Blog** (selected) / **LinkedIn** / **Twitter**; user
message **"Make it shorter and punchier"**; AI response **"Stop wasting time on redundant
tasks. Our new automated workflow instantly organizes your digital assets, freeing up hours
of your week for actual creative work."**; **Accept** / **Discard** actions; input placeholder
**"Tell me what to change..."**.

```dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

enum RefinerTarget { blog, linkedin, twitter }

class RefinerMessage {
  const RefinerMessage({required this.isUser, required this.text});
  final bool isUser;
  final String text;
}

class RefinerChatSheet extends StatefulWidget {
  const RefinerChatSheet({super.key});

  @override
  State<RefinerChatSheet> createState() => _RefinerChatSheetState();
}

class _RefinerChatSheetState extends State<RefinerChatSheet> {
  RefinerTarget _target = RefinerTarget.blog;
  final _inputCtrl = TextEditingController();

  // Sample history matching the mockup exactly.
  final List<RefinerMessage> _messages = const [
    RefinerMessage(isUser: true, text: 'Make it shorter and punchier'),
    RefinerMessage(
      isUser: false,
      text: 'Stop wasting time on redundant tasks. Our new automated workflow '
          'instantly organizes your digital assets, freeing up hours of your '
          'week for actual creative work.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.70,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.close, color: AppColors.textSecondary),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _targetChip('Blog', RefinerTarget.blog, icon: Icons.edit_note_rounded),
                const SizedBox(width: 8),
                _targetChip('LinkedIn', RefinerTarget.linkedin),
                const SizedBox(width: 8),
                _targetChip('Twitter', RefinerTarget.twitter),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _messages.length,
              itemBuilder: (context, i) => _bubble(_messages[i]),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).viewInsets.bottom + 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    style: AppTextStyles.body,
                    decoration: InputDecoration(
                      hintText: 'Tell me what to change...',
                      hintStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                      filled: true,
                      fillColor: AppColors.bgSurfaceWarm,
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
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(color: AppColors.accentPrimary, shape: BoxShape.circle),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 20),
                    onPressed: () {
                      // context.read<RefinerBloc>().add(RefineRequested(
                      //   target: _target, message: _inputCtrl.text));
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _targetChip(String label, RefinerTarget value, {IconData? icon}) {
    final selected = _target == value;
    return GestureDetector(
      onTap: () => setState(() => _target = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentPrimary : AppColors.bgSurfaceWarm,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: selected ? Colors.white : AppColors.textPrimary),
              const SizedBox(width: 4),
            ],
            Text(label,
                style: AppTextStyles.caption.copyWith(
                    fontSize: 13, color: selected ? Colors.white : AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }

  Widget _bubble(RefinerMessage m) {
    if (m.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          constraints: const BoxConstraints(maxWidth: 260),
          decoration: BoxDecoration(color: AppColors.accentPrimary, borderRadius: BorderRadius.circular(18)),
          child: Text(m.text, style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(color: AppColors.bgSurfaceWarm, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(m.text, style: AppTextStyles.body),
            const SizedBox(height: 12),
            Row(
              children: [
                _pillAction('Accept', Icons.check, AppColors.success, filled: true, onTap: () {}),
                const SizedBox(width: 8),
                _pillAction('Discard', Icons.close, AppColors.textSecondary, filled: false, onTap: () {}),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillAction(String label, IconData icon, Color color,
      {required bool filled, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: filled ? color : Colors.white,
          border: filled ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: filled ? Colors.white : color),
            const SizedBox(width: 4),
            Text(label, style: AppTextStyles.caption.copyWith(
                fontSize: 13, color: filled ? Colors.white : AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}
```

---

## 2. Projects History Screen (`lib/features/projects_history/presentation/pages/projects_history_screen.dart`)

Exact data from mockup: **Urban Renewal Concept** / 2 days ago / COMPLETED; **Q3 Branding
Deck** / Yesterday / FAILED (swiped open revealing delete); **Client Presentation** / Just
now / PROCESSING.

```dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/status_badge.dart';

class HistoryProject {
  const HistoryProject({
    required this.title,
    required this.date,
    required this.status,
    required this.thumbnail,
  });
  final String title;
  final String date;
  final ProjectStatus status;
  final String thumbnail;
}

class ProjectsHistoryScreen extends StatelessWidget {
  const ProjectsHistoryScreen({super.key});

  static const _projects = [
    HistoryProject(
      title: 'Urban Renewal Concept',
      date: '2 days ago',
      status: ProjectStatus.completed,
      thumbnail: 'assets/thumbs/urban_renewal.jpg',
    ),
    HistoryProject(
      title: 'Q3 Branding Deck',
      date: 'Yesterday',
      status: ProjectStatus.failed,
      thumbnail: 'assets/thumbs/branding.jpg',
    ),
    HistoryProject(
      title: 'Client Presentation',
      date: 'Just now',
      status: ProjectStatus.processing,
      thumbnail: 'assets/thumbs/client_presentation.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      bottomNavigationBar: AppBottomNav(currentIndex: 1, onTap: (_) {}),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: 'Search projects...',
                                hintStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
                    ),
                    child: const Icon(Icons.tune_rounded, color: AppColors.textPrimary, size: 20),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                itemCount: _projects.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _ProjectRow(project: _projects[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({required this.project});
  final HistoryProject project;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(project.title),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        // context.read<HistoryBloc>().add(ProjectDeleted(project.title));
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: project.status == ProjectStatus.failed
              ? const Border(left: BorderSide(color: AppColors.error, width: 4))
              : null,
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 52,
                height: 52,
                color: AppColors.bgSurfaceWarm,
                child: Image.asset(project.thumbnail, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox()),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.title, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 2),
                  Text(project.date, style: AppTextStyles.caption),
                ],
              ),
            ),
            StatusBadge(status: project.status),
          ],
        ),
      ),
    );
  }
}
```

---

## 3. Pro Upgrade Screen (`lib/features/monetization/presentation/pages/pro_upgrade_screen.dart`)

Exact data: title **OmniScribe Studio** + **PRO** badge; headline **"Unlock Your Full Creative
Potential"**; sub **"Elevate your studio experience with advanced AI tools and premium
exports."**; Monthly/Yearly toggle, **$29/mo** (Monthly) / **$290** (Yearly); 5 feature
bullets; **Upgrade to Pro** CTA; **Restore Purchases**; **"Subscription auto-renews. Cancel
anytime."**; **Terms & Privacy Policy**; bottom nav labeled **Studio / Drafts / Upgrade
(active) / Account**.

```dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_pill_button.dart';

enum ProPlan { monthly, yearly }

class ProUpgradeScreen extends StatefulWidget {
  const ProUpgradeScreen({super.key});

  @override
  State<ProUpgradeScreen> createState() => _ProUpgradeScreenState();
}

class _ProUpgradeScreenState extends State<ProUpgradeScreen> {
  ProPlan _plan = ProPlan.monthly;

  static const _features = [
    'Unlimited AI Video-to-Post Generations',
    'Custom Voice Cloning (3 slots)',
    '4K Premium Video Exports',
    'No Watermarks',
    'Priority 24/7 Support',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      bottomNavigationBar: _ProBottomNav(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textPrimary),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Text('OmniScribe Studio',
                        style: AppTextStyles.h2.copyWith(color: AppColors.accentPrimary)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentPrimary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.star_rounded, color: Colors.white, size: 12),
                        const SizedBox(width: 4),
                        Text('PRO', style: AppTextStyles.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    Text('Unlock Your Full Creative\nPotential',
                        textAlign: TextAlign.center, style: AppTextStyles.h1),
                    const SizedBox(height: 8),
                    Text(
                      'Elevate your studio experience with advanced AI tools and premium exports.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 24, offset: const Offset(0, 6))],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.bgSurfaceWarm,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                Expanded(child: _planTab('Monthly', ProPlan.monthly)),
                                Expanded(child: _planTab('Yearly', ProPlan.yearly)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          RichText(
                            text: TextSpan(children: [
                              TextSpan(
                                text: _plan == ProPlan.monthly ? '\$29' : '\$290',
                                style: AppTextStyles.display.copyWith(color: AppColors.accentPrimary, fontSize: 32),
                              ),
                              if (_plan == ProPlan.monthly)
                                TextSpan(text: '/mo', style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
                            ]),
                          ),
                          const SizedBox(height: 20),
                          ..._features.map((f) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20, height: 20,
                                      decoration: const BoxDecoration(color: AppColors.accentPrimary, shape: BoxShape.circle),
                                      child: const Icon(Icons.check, color: Colors.white, size: 13),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: Text(f, style: AppTextStyles.body)),
                                  ],
                                ),
                              )),
                          const SizedBox(height: 12),
                          AppPillButton(
                            label: 'Upgrade to Pro',
                            style: PillButtonStyle.solid,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () {},
                      child: Text('Restore Purchases',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary)),
                    ),
                    Text('Subscription auto-renews. Cancel anytime.',
                        style: AppTextStyles.caption, textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text('Terms & Privacy Policy',
                        style: AppTextStyles.caption.copyWith(decoration: TextDecoration.underline)),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _planTab(String label, ProPlan value) {
    final active = _plan == value;
    return GestureDetector(
      onTap: () => setState(() => _plan = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.accentPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: AppTextStyles.bodyMedium.copyWith(color: active ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }
}

class _ProBottomNav extends StatelessWidget {
  static const _items = [
    (Icons.auto_awesome_rounded, 'Studio'),
    (Icons.description_outlined, 'Drafts'),
    (Icons.workspace_premium_rounded, 'Upgrade'),
    (Icons.person_outline_rounded, 'Account'),
  ];

  @override
  Widget build(BuildContext context) {
    const activeIndex = 2; // "Upgrade" active per mockup
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 24, offset: const Offset(0, 6))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(_items.length, (i) {
          final active = i == activeIndex;
          final (icon, label) = _items[i];
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: active ? AppColors.accentPrimary : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: active ? Colors.white : AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(label, style: AppTextStyles.caption.copyWith(
                  fontSize: 10, color: active ? AppColors.accentPrimary : AppColors.textSecondary)),
            ],
          );
        }),
      ),
    );
  }
}
```

---

## 4. Referral & Invite Screen (`lib/features/referral/presentation/pages/referral_invite_screen.dart`)

Exact data: **"Spread the Spark"**; sub **"Invite friends to join the studio and earn free Pro
credits for every successful referral."**; hero image card with **PRO REWARD** badge;
**"Get 1 month of Pro"**; sub **"For every friend who signs up and creates their first
project."**; referral link **omniscribe.studio/ref/OMNI-CREATOR-2024** + **Copy Link**;
**Quick Share**: Message / Post / WhatsApp / Email; **Your Impact** section with **REWARDS
STATUS** badge, **12 FRIENDS INVITED**, **3 mo PRO EARNED**, note **"Next reward: 1 month of
Pro after 3 more signups."**; **Recent Referrals**: Sarah Jenkins — Pending — Joined today;
Marcus Thorne — Completed — Joined 2 days ago.

```dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_pill_button.dart';

class ReferralEntry {
  const ReferralEntry({
    required this.initial,
    required this.name,
    required this.joined,
    required this.completed,
  });
  final String initial;
  final String name;
  final String joined;
  final bool completed;
}

class ReferralInviteScreen extends StatelessWidget {
  const ReferralInviteScreen({super.key});

  static const _referrals = [
    ReferralEntry(initial: 'S', name: 'Sarah Jenkins', joined: 'Joined today', completed: false),
    ReferralEntry(initial: 'M', name: 'Marcus Thorne', joined: 'Joined 2 days ago', completed: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      bottomNavigationBar: _IconOnlyNav(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            Row(
              children: [
                const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('OmniScribe Studio',
                      style: AppTextStyles.h2.copyWith(color: AppColors.accentPrimary)),
                ),
                const CircleAvatar(radius: 16, backgroundColor: AppColors.bgSurfaceWarm,
                    child: Icon(Icons.person, size: 16, color: AppColors.accentPrimary)),
              ],
            ),
            const SizedBox(height: 20),
            Text('Spread the Spark', style: AppTextStyles.h1),
            const SizedBox(height: 6),
            Text(
              'Invite friends to join the studio and earn free Pro credits for every '
              'successful referral.',
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 150,
                width: double.infinity,
                color: AppColors.bgSurfaceWarm,
                alignment: Alignment.center,
                child: Image.asset('assets/referral/invite_hero.jpg', fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.card_giftcard_rounded,
                        size: 40, color: AppColors.accentPrimary)),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Icon(Icons.star_rounded, size: 14, color: AppColors.accentPrimary),
              const SizedBox(width: 4),
              Text('PRO REWARD', style: AppTextStyles.caption.copyWith(
                  color: AppColors.accentPrimary, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            ]),
            const SizedBox(height: 6),
            Text('Get 1 month of Pro', style: AppTextStyles.h2),
            const SizedBox(height: 4),
            Text('For every friend who signs up and creates their first project.',
                style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Text('Your Unique Referral Link', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
              ),
              child: Row(children: [
                const Icon(Icons.link_rounded, size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('omniscribe.studio/ref/OMNI-\nCREATOR-2024',
                      style: AppTextStyles.body.copyWith(fontSize: 13)),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            AppPillButton(label: 'Copy Link', icon: Icons.copy_rounded, onPressed: () {}),
            const SizedBox(height: 24),
            Text('Quick Share', style: AppTextStyles.h2),
            const SizedBox(height: 12),
            Row(children: [
              _shareTile(Icons.message_outlined, 'Message'),
              const SizedBox(width: 10),
              _shareTile(Icons.share_rounded, 'Post'),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              _shareTile(Icons.chat_rounded, 'WhatsApp'),
              const SizedBox(width: 10),
              _shareTile(Icons.email_outlined, 'Email'),
            ]),
            const SizedBox(height: 24),
            Row(children: [
              Text('Your Impact', style: AppTextStyles.h2),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.bgSurfaceWarm, borderRadius: BorderRadius.circular(12)),
                child: Text('REWARDS STATUS', style: AppTextStyles.caption.copyWith(fontSize: 10)),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('12', style: AppTextStyles.display.copyWith(color: AppColors.accentPrimary)),
                    Text('FRIENDS INVITED', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                  ]),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('3 mo', style: AppTextStyles.display.copyWith(color: AppColors.accentPrimary)),
                    Text('PRO EARNED', style: AppTextStyles.caption.copyWith(fontSize: 10)),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text('Next reward: 1 month of Pro after 3 more signups.',
                    style: AppTextStyles.caption),
              ),
            ]),
            const SizedBox(height: 24),
            Text('Recent Referrals', style: AppTextStyles.h2),
            const SizedBox(height: 12),
            ..._referrals.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
                  ),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.bgSurfaceWarm,
                      child: Text(r.initial, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.accentPrimary)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.name, style: AppTextStyles.bodyMedium),
                        Text(r.joined, style: AppTextStyles.caption),
                      ]),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: r.completed ? AppColors.successBg : AppColors.warningBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(r.completed ? 'Completed' : 'Pending',
                          style: AppTextStyles.caption.copyWith(
                              color: r.completed ? AppColors.success : AppColors.warning,
                              fontWeight: FontWeight.w700)),
                    ),
                  ]),
                )),
          ],
        ),
      ),
    );
  }

  Widget _shareTile(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
        ),
        child: Column(children: [
          Icon(icon, color: AppColors.accentPrimary),
          const SizedBox(height: 6),
          Text(label, style: AppTextStyles.caption),
        ]),
      ),
    );
  }
}

class _IconOnlyNav extends StatelessWidget {
  static const _icons = [
    Icons.home_rounded,
    Icons.auto_awesome_rounded,
    Icons.favorite_rounded, // referral tab active per mockup
    Icons.settings_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    const activeIndex = 2;
    return Container(
      margin: const EdgeInsets.fromLTRB(50, 0, 50, 12),
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 24, offset: const Offset(0, 6))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(_icons.length, (i) {
          final active = i == activeIndex;
          return Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: active ? AppColors.accentPrimary : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(_icons[i], size: 20, color: active ? Colors.white : AppColors.textSecondary),
          );
        }),
      ),
    );
  }
}
```

---

## Notes / Assumptions
- All 4 screens assume the shared design-system files from `allscreenscode.md` (`AppColors`,
  `AppTextStyles`, `AppPillButton`, `AppCard`, `AppBottomNav`, `StatusBadge`) already exist in
  the project — import paths above point at where those live per `trd.md`'s folder structure.
- **Pro Upgrade** and **Referral & Invite** are v1.x monetization/growth additions layered on
  top of the original MVP scope in `prd.md` — they'll need their own `SubscriptionBloc` /
  `ReferralBloc` and matching Supabase tables (`subscriptions`, `referrals`) added to `db.md`
  before wiring real data; the widgets above are UI-complete with mock data standing in.
- Referral link, referral stats (12 invited / 3 mo earned), and the two sample referral rows
  are hardcoded exactly as shown in your mockup — replace with live `ReferralBloc` state when
  integrating.
- The `Dismissible` swipe-to-delete on Projects History matches FR-63 / `testcases.md`
  TC-HIST-05 — wire `onDismissed` to the real `HistoryBloc` delete event.
