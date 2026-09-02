# rem2.md — OmniScribe Studio
### Flutter Code for 3 More Screens: Settings, Notifications, Help Center

Pixel-matched to the mockup screenshots + exact copy/data you provided. Uses the same
`AppColors` / `AppTextStyles` / `AppPillButton` / `AppCard` / `AppBottomNav` design system
established in `allscreenscode.md` — import paths assume this file's widgets live under
`lib/features/<feature>/presentation/pages/` per `trd.md`.

---

## 1. Settings Screen (`lib/features/settings/presentation/pages/settings_screen.dart`)

Exact data from mockup: user **Sarah Jenkins** / sarah.jenkins@example.com; **ACCOUNT**
(Plan & Billing, Personal Info, Password); **STUDIO PREFERENCES** (Default Language —
English (US), AI Tone of Voice — Professional, Output Formats); **NOTIFICATIONS** (Push
Notifications ON, Email Digests OFF); **SUPPORT** (Help Center, Feedback, Privacy Policy);
**Sign Out**.

```dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_bottom_nav.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailDigests = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      bottomNavigationBar: AppBottomNav(currentIndex: 2, onTap: (_) {}),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Text('OmniScribe', textAlign: TextAlign.center, style: AppTextStyles.h1),
                ),
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.bgSurfaceWarm,
                  child: Icon(Icons.person, size: 16, color: AppColors.accentPrimary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: Column(
                children: [
                  const CircleAvatar(radius: 40, backgroundColor: AppColors.bgSurfaceWarm),
                  const SizedBox(height: 12),
                  Text('Sarah Jenkins', style: AppTextStyles.h1),
                  Text('sarah.jenkins@example.com', style: AppTextStyles.caption),
                ],
              ),
            ),
            const SizedBox(height: 28),
            _sectionHeader('ACCOUNT'),
            _sectionCard([
              _row(Icons.credit_card_rounded, 'Plan & Billing', trailing: _chevron()),
              _row(Icons.person_outline_rounded, 'Personal Info', trailing: _chevron()),
              _row(Icons.lock_outline_rounded, 'Password', trailing: _chevron()),
            ]),
            const SizedBox(height: 24),
            _sectionHeader('STUDIO PREFERENCES'),
            _sectionCard([
              _row(Icons.language_rounded, 'Default Language',
                  trailing: _valueChevron('English (US)')),
              _row(Icons.record_voice_over_rounded, 'AI Tone of Voice',
                  trailing: _valueChevron('Professional')),
              _row(Icons.description_outlined, 'Output Formats', trailing: _chevron()),
            ]),
            const SizedBox(height: 24),
            _sectionHeader('NOTIFICATIONS'),
            _sectionCard([
              _row(Icons.notifications_none_rounded, 'Push Notifications',
                  trailing: Switch(
                    value: _pushNotifications,
                    activeColor: AppColors.accentPrimary,
                    onChanged: (v) => setState(() => _pushNotifications = v),
                  )),
              _row(Icons.mail_outline_rounded, 'Email Digests',
                  trailing: Switch(
                    value: _emailDigests,
                    activeColor: AppColors.accentPrimary,
                    onChanged: (v) => setState(() => _emailDigests = v),
                  )),
            ]),
            const SizedBox(height: 24),
            _sectionHeader('SUPPORT'),
            _sectionCard([
              _row(Icons.help_outline_rounded, 'Help Center',
                  trailing: const Icon(Icons.open_in_new_rounded, size: 16, color: AppColors.textSecondary)),
              _row(Icons.forum_outlined, 'Feedback', trailing: _chevron()),
              _row(Icons.privacy_tip_outlined, 'Privacy Policy',
                  trailing: const Icon(Icons.open_in_new_rounded, size: 16, color: AppColors.textSecondary)),
            ]),
            const SizedBox(height: 28),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.bgSurfaceWarm,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.logout_rounded, size: 16, color: AppColors.error),
                  const SizedBox(width: 8),
                  Text('Sign Out', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 4),
        child: Text(label, style: AppTextStyles.caption.copyWith(letterSpacing: 0.5)),
      );

  Widget _sectionCard(List<Widget> rows) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            for (int i = 0; i < rows.length; i++) ...[
              rows[i],
              if (i != rows.length - 1) const Divider(height: 1, color: AppColors.border, indent: 16, endIndent: 16),
            ],
          ],
        ),
      );

  Widget _row(IconData icon, String label, {required Widget trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.accentPrimary),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
          trailing,
        ],
      ),
    );
  }

  Widget _chevron() => const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary);

  Widget _valueChevron(String value) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: AppTextStyles.caption),
          const SizedBox(width: 4),
          _chevron(),
        ],
      );
}
```

---

## 2. Notifications Screen (`lib/features/notifications/presentation/pages/notifications_screen.dart`)

Exact data from mockup, grouped by **Today** / **Yesterday**:
- "Your video 'Q3 Product Launch' is ready for review." — 2 hours ago
- "Try the new 'AI Tone of Voice' refiner now." — 5 hours ago
- "Subscription successfully renewed." — Yesterday, 10:00 AM
- "Your LinkedIn post is drafted and ready to export." — Yesterday, 2:30 PM
- Footer: "No more notifications"

```dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_bottom_nav.dart';

class NotificationItem {
  const NotificationItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.text,
    required this.time,
  });
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String text;
  final String time;
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _today = [
    NotificationItem(
      icon: Icons.check_circle_rounded,
      iconBg: AppColors.accentPrimary,
      iconColor: Colors.white,
      text: "Your video 'Q3 Product Launch' is ready for review.",
      time: '2 hours ago',
    ),
    NotificationItem(
      icon: Icons.auto_awesome_rounded,
      iconBg: AppColors.bgSurfaceWarm,
      iconColor: AppColors.accentPrimary,
      text: "Try the new 'AI Tone of Voice' refiner now.",
      time: '5 hours ago',
    ),
  ];

  static const _yesterday = [
    NotificationItem(
      icon: Icons.credit_card_rounded,
      iconBg: AppColors.bgSurfaceWarm,
      iconColor: AppColors.accentPrimary,
      text: 'Subscription successfully renewed.',
      time: 'Yesterday, 10:00 AM',
    ),
    NotificationItem(
      icon: Icons.share_rounded,
      iconBg: AppColors.bgSurfaceWarm,
      iconColor: AppColors.accentPrimary,
      text: 'Your LinkedIn post is drafted and ready to export.',
      time: 'Yesterday, 2:30 PM',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      bottomNavigationBar: AppBottomNav(currentIndex: 2, onTap: (_) {}),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Text('Notifications',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(color: AppColors.accentPrimary)),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded, color: AppColors.textPrimary),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text('Today', style: AppTextStyles.h2),
            ),
            ..._today.map(_notifCard),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text('Yesterday', style: AppTextStyles.h2),
            ),
            ..._yesterday.map(_notifCard),
            const SizedBox(height: 20),
            Center(
              child: Text('No more notifications', style: AppTextStyles.caption),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notifCard(NotificationItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: item.iconBg, shape: BoxShape.circle),
            child: Icon(item.icon, size: 18, color: item.iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.text, style: AppTextStyles.body.copyWith(fontSize: 14)),
                const SizedBox(height: 4),
                Text(item.time, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## 3. Help Center Screen (`lib/features/support/presentation/pages/help_center_screen.dart`)

Exact data from mockup: headline **"How can we help?"**; sub **"Find answers and get back to
creating."**; search **"Search for articles..."**; 4 category cards (Getting Started/Setup &
basics, AI Content/Prompts & generation, Account/Billing & plans, Troubleshoot/Fixes &
errors); **Frequently Asked** — "How do I export to LinkedIn?", "What video formats are
supported?", "How do I change my voice clone?", **View all FAQs**; **"Still need help?"**
card with **Chat** / **Email** actions.

```dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_pill_button.dart';

class HelpCategory {
  const HelpCategory({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;
}

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  static const _categories = [
    HelpCategory(icon: Icons.rocket_launch_rounded, title: 'Getting Started', subtitle: 'Setup & basics'),
    HelpCategory(icon: Icons.auto_awesome_rounded, title: 'AI Content', subtitle: 'Prompts & generation'),
    HelpCategory(icon: Icons.credit_card_rounded, title: 'Account', subtitle: 'Billing & plans'),
    HelpCategory(icon: Icons.build_outlined, title: 'Troubleshoot', subtitle: 'Fixes & errors'),
  ];

  static const _faqs = [
    'How do I export to LinkedIn?',
    'What video formats are supported?',
    'How do I change my voice clone?',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      bottomNavigationBar: AppBottomNav(currentIndex: 2, onTap: (_) {}),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Text('Help Center',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(color: AppColors.accentPrimary)),
                ),
                const CircleAvatar(radius: 16, backgroundColor: AppColors.bgSurfaceWarm),
              ],
            ),
            const SizedBox(height: 16),
            Text('How can we help?', style: AppTextStyles.display.copyWith(color: AppColors.accentPrimary, fontSize: 22)),
            const SizedBox(height: 4),
            Text('Find answers and get back to creating.',
                style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
              ),
              child: Row(children: [
                const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search for articles...',
                      hintStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 20),
            Text('Categories', style: AppTextStyles.h2),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: _categories.map((c) => _categoryCard(c)).toList(),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Frequently Asked', style: AppTextStyles.h2),
                  const SizedBox(height: 8),
                  ..._faqs.map((q) => ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(q, style: AppTextStyles.body.copyWith(fontSize: 14)),
                        iconColor: AppColors.accentPrimary,
                        collapsedIconColor: AppColors.textSecondary,
                        children: const [
                          Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Answer content goes here.'),
                            ),
                          ),
                        ],
                      )),
                  Center(
                    child: TextButton(
                      onPressed: () {},
                      child: Text('View all FAQs',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.accentPrimary)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bgSurfaceWarm,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text('Still need help?', style: AppTextStyles.h2.copyWith(color: AppColors.accentPrimary)),
                  const SizedBox(height: 4),
                  Text('Our support team is ready to assist you.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: AppPillButton(
                        label: 'Chat',
                        icon: Icons.chat_bubble_outline_rounded,
                        style: PillButtonStyle.solid,
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppPillButton(
                        label: 'Email',
                        icon: Icons.email_outlined,
                        style: PillButtonStyle.outlined,
                        onPressed: () {},
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryCard(HelpCategory c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(color: AppColors.bgSurfaceWarm, shape: BoxShape.circle),
            child: Icon(c.icon, size: 16, color: AppColors.accentPrimary),
          ),
          const SizedBox(height: 8),
          Text(c.title, style: AppTextStyles.bodyMedium.copyWith(fontSize: 13)),
          Text(c.subtitle, style: AppTextStyles.caption.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}
```

---

## Notes / Assumptions
- All 3 screens assume the shared design-system files from `allscreenscode.md` (`AppColors`,
  `AppTextStyles`, `AppPillButton`, `AppBottomNav`) already exist in the project.
- Settings' avatar photo, toggle states, and profile text are hardcoded to match the mockup
  exactly (Sarah Jenkins) — wire to `ProfileBloc`/Supabase `profiles` row per `db.md` when
  integrating live data.
- Notifications' 4 sample entries match `notifications_log` shape from `db.md` — map real
  rows to `NotificationItem` (icon/color chosen per notification type) instead of the
  hardcoded list shown here.
- Help Center is a **new v1.x support screen** beyond the original `srs.md` scope (not in the
  original FR list) — the FAQ `ExpansionTile` answers and category taps are UI-only stubs;
  wire them to real content (a CMS table or static content bundle) before shipping.
- The **Admin Error Logs** screen data you pasted alongside these 3 (Error IDs, timestamps,
  error types) doesn't have a matching image in this message — that screen was already coded
  in `stitch-full-design-v2.md`'s spec; let me know if you want its Flutter code added to a
  `rem3.md` with real column data from your paste.
