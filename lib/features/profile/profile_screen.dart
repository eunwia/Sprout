import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/constants.dart';
import 'package:sprout/core/shop_catalog.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';
import 'package:sprout/data/models/student_profile.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/features/milestones/milestone_modal.dart';
import 'package:sprout/features/profile/companies_screen.dart';
import 'package:sprout/features/profile/help_tips_screen.dart';
import 'package:sprout/features/shop/shop_screen.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/chunky_card.dart';
import 'package:sprout/shared/confirm_dialog.dart';

/// Student Profile screen styled with [AppAssets.intyId] as a chunky Student
/// ID card, gamification stats, badges grid, and settings.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final totalHours = ref.watch(totalHoursProvider);
    final totalXp = ref.watch(totalXpProvider);
    final leafCoins = ref.watch(leafCoinsProvider);
    final streak = ref.watch(streakDaysProvider);
    final logsCount = ref.watch(logsProvider).length;
    final unlockedBadges = ref.watch(unlockedBadgeIdsProvider);

    final rank = AppUtils.rankForXp(totalXp);
    final level = AppUtils.levelForXp(totalXp);
    final levelProgress = AppUtils.levelProgress(totalXp);
    final idTheme = ShopCatalog.idThemeFor(profile.equippedIdThemeId);
    final idMascotAsset = profile.equippedMascotId == ShopCatalog.defaultMascotId
        ? AppAssets.intyId
        : ShopCatalog.mascotAssetFor(profile.equippedMascotId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
        actions: [
          IconButton(
            onPressed: () => _showEditProfileDialog(context, ref),
            icon: const Icon(Icons.edit_rounded),
            tooltip: 'Edit Profile',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Student ID Card featuring equipped lanyard theme & mascot
          _StudentIdCard(
            name: profile.name,
            school: profile.school,
            company: profile.company,
            course: profile.course,
            studentId: profile.studentId,
            totalHours: totalHours,
            requiredHours: profile.requiredHours,
            rank: rank,
            level: level,
            levelProgress: levelProgress,
            idTheme: idTheme,
            mascotAsset: idMascotAsset,
          ),

          const SizedBox(height: 16),

          // Stats grid
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: AppColors.orange,
                  value: '$streak days',
                  label: profile.streakFreezes > 0
                      ? 'Streak • ${profile.streakFreezes}❄'
                      : 'Streak',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.bolt_rounded,
                  iconColor: AppColors.amberShadow,
                  value: '$totalXp XP',
                  label: 'Total XP',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.schedule_rounded,
                  iconColor: AppColors.primary,
                  value: AppUtils.formatHours(totalHours),
                  label: 'Hours Logged',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.book_rounded,
                  iconColor: AppColors.sky,
                  value: '$logsCount',
                  label: 'Log Entries',
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Badges grid
          Row(
            children: [
              Text(
                'Badges',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              Text(
                '${unlockedBadges.length}/${AppConstants.badges.length} unlocked',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: AppConstants.badges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.18,
            ),
            itemBuilder: (context, index) {
              final badge = AppConstants.badges[index];
              final isUnlocked = unlockedBadges.contains(badge.id);

              return ChunkyCard(
                padding: const EdgeInsets.all(12),
                borderColor: isUnlocked ? badge.color : context.cardBorder,
                onTap: () {
                  if (isUnlocked) {
                    showMilestoneModal(
                      context,
                      title: badge.title,
                      subtitle: badge.description,
                      xpGained: 0,
                      badgeLabel: 'Unlocked Badge',
                    );
                  } else {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.textPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          content: Text(
                            'Locked: ${badge.description}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      );
                  }
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isUnlocked
                            ? badge.color.withValues(alpha: 0.16)
                            : context.cardBorder.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isUnlocked ? badge.color : context.cardBorder,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        isUnlocked ? badge.icon : Icons.lock_rounded,
                        color: isUnlocked ? badge.color : context.mutedText,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      badge.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: isUnlocked
                                ? Theme.of(context).colorScheme.onSurface
                                : context.mutedText,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isUnlocked ? 'Unlocked!' : 'Keep going',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isUnlocked ? badge.color : context.mutedText,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 22),

          // Quick tools & settings
          Text(
            'Explore & Settings',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          ChunkyCard(
            borderColor: AppColors.amber,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ShopScreen(),
                ),
              );
            },
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.amberSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.amber, width: 2),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: AppColors.amberShadow,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sprout Shop',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        '$leafCoins Leaf Coins • Themes, lanyards, mascots & freezes',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ChunkyCard(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CompaniesScreen(),
                ),
              );
            },
            child: Row(
              children: [
                Image.asset(AppAssets.intySearching, width: 44, height: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Find Companies',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        'Browse saved OJT partners & contacts',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ChunkyCard(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const HelpTipsScreen(),
                ),
              );
            },
            child: Row(
              children: [
                Image.asset(AppAssets.intyThinking, width: 44, height: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('OJT Tips & FAQs',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        'Daily advice from Inty & XP guide',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ChunkyCard(
            onTap: () {
              HapticFeedback.selectionClick();
              ref.read(profileProvider.notifier).replayTour();
            },
            child: Row(
              children: [
                Image.asset(AppAssets.intyStandStill, width: 44, height: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Replay App Tour',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        'Let Inty walk you through every feature again',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ChunkyCard(
            child: Row(
              children: [
                const Icon(Icons.dark_mode_rounded, color: AppColors.purple),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dark Theme',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        'Easy on the eyes for late-night reports',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: profile.darkMode,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    ref.read(profileProvider.notifier).toggleDarkMode(v);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ChunkyButton(
            label: 'RESET ALL DATA',
            icon: Icons.delete_sweep_rounded,
            variant: ChunkyButtonVariant.outline,
            onPressed: () async {
              final ok = await showSproutConfirmDialog(
                context: context,
                title: 'Reset all data?',
                message:
                    'This permanently clears your profile, OJT logs, requirements, companies, and shop unlocks so you can start fresh.',
                confirmLabel: 'RESET ALL',
                cancelLabel: 'KEEP MINE',
                confirmVariant: ChunkyButtonVariant.danger,
              );
              if (ok) {
                await ref.read(profileProvider.notifier).resetAllData();
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final profile = ref.read(profileProvider);
    final updated = await showDialog<StudentProfile>(
      context: context,
      builder: (_) => _EditProfileDialog(profile: profile),
    );

    if (updated != null) {
      await ref.read(profileProvider.notifier).updateProfile(updated);
    }
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.profile});

  final StudentProfile profile;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _schoolCtrl;
  late final TextEditingController _courseCtrl;
  late final TextEditingController _companyCtrl;
  late final TextEditingController _hoursCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _schoolCtrl = TextEditingController(text: widget.profile.school);
    _courseCtrl = TextEditingController(text: widget.profile.course);
    _companyCtrl = TextEditingController(text: widget.profile.company);
    _hoursCtrl = TextEditingController(
      text: widget.profile.requiredHours.toInt().toString(),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _schoolCtrl.dispose();
    _courseCtrl.dispose();
    _companyCtrl.dispose();
    _hoursCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final profile = widget.profile;
    final parsedHours =
        double.tryParse(_hoursCtrl.text.trim()) ?? profile.requiredHours;
    final updated = profile.copyWith(
      name: _nameCtrl.text.trim().isEmpty
          ? profile.name
          : _nameCtrl.text.trim(),
      school: _schoolCtrl.text.trim().isEmpty
          ? profile.school
          : _schoolCtrl.text.trim(),
      course: _courseCtrl.text.trim(),
      company: _companyCtrl.text.trim(),
      requiredHours: parsedHours.clamp(20, 2000),
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: context.cardBorder, width: 2),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit Student ID',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _schoolCtrl,
              decoration: const InputDecoration(labelText: 'School'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _courseCtrl,
              decoration: const InputDecoration(labelText: 'Course / Program'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _companyCtrl,
              decoration:
                  const InputDecoration(labelText: 'Host Company (Optional)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _hoursCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Required OJT Hours'),
            ),
            const SizedBox(height: 18),
            ChunkyButton(
              label: 'SAVE CHANGES',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentIdCard extends StatelessWidget {
  const _StudentIdCard({
    required this.name,
    required this.school,
    required this.company,
    required this.course,
    required this.studentId,
    required this.totalHours,
    required this.requiredHours,
    required this.rank,
    required this.level,
    required this.levelProgress,
    required this.idTheme,
    required this.mascotAsset,
  });

  final String name;
  final String school;
  final String company;
  final String course;
  final String studentId;
  final double totalHours;
  final double requiredHours;
  final RankInfo rank;
  final int level;
  final double levelProgress;
  final IdCardThemeData idTheme;
  final String mascotAsset;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: idTheme.borderColor, width: 2.5),
      ),
      child: Column(
        children: [
          // Lanyard header strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [idTheme.headerStart, idTheme.headerEnd],
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(19)),
            ),
            child: Row(
              children: [
                const Icon(Icons.badge_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  idTheme.headerLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                Text(
                  '#$studentId',
                  style: TextStyle(
                    color: idTheme.idBadgeTextColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: idTheme.avatarBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: idTheme.borderColor,
                          width: 2,
                        ),
                      ),
                      child: Image.asset(
                        mascotAsset,
                        width: 74,
                        height: 74,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            course.isEmpty ? 'OJT Intern' : course,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: context.accent,
                                      fontWeight: FontWeight.w800,
                                    ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.school_rounded,
                                  size: 15, color: context.mutedText),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  school,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.business_rounded,
                                  size: 15, color: context.mutedText),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  company.isEmpty
                                      ? 'Host company not set'
                                      : company,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(height: 1, color: context.cardBorder),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(rank.icon, color: AppColors.primary, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      '${rank.name} • Level $level',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      '${AppUtils.formatHours(totalHours)} / ${requiredHours.toInt()}h',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearPercentIndicator(
                  padding: EdgeInsets.zero,
                  lineHeight: 12,
                  percent: levelProgress.clamp(0.0, 1.0),
                  barRadius: const Radius.circular(8),
                  backgroundColor: context.cardBorder,
                  progressColor: AppColors.amber,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ChunkyCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
