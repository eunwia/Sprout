import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/features/journal/log_screen.dart';
import 'package:sprout/features/onboarding/inty_tour_overlay.dart';
import 'package:sprout/features/path/path_screen.dart';
import 'package:sprout/features/profile/help_tips_screen.dart';
import 'package:sprout/features/profile/profile_screen.dart';
import 'package:sprout/features/requirements/requirements_screen.dart';

/// Main 4-tab bottom navigation shell: Path, Log, Requirements, Profile.
class SproutShell extends ConsumerWidget {
  const SproutShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navIndexProvider);
    final showTour =
        !ref.watch(profileProvider.select((p) => p.hasCompletedTour));

    final pages = <Widget>[
      PathScreen(
        onOpenHelpTips: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const HelpTipsScreen(),
            ),
          );
        },
      ),
      const LogScreen(),
      const RequirementsScreen(),
      const ProfileScreen(),
    ];

    return Stack(
      children: [
        Scaffold(
          body: IndexedStack(
            index: currentIndex,
            children: [
              for (var i = 0; i < pages.length; i++)
                TickerMode(
                  enabled: currentIndex == i,
                  child: pages[i],
                ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: context.cardSurface,
              border: Border(
                top: BorderSide(color: context.cardBorder, width: 2),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    _NavItem(
                      icon: Icons.route_rounded,
                      label: 'Path',
                      selected: currentIndex == 0,
                      onTap: () => _selectTab(ref, 0),
                    ),
                    _NavItem(
                      icon: Icons.timer_rounded,
                      label: 'Log',
                      selected: currentIndex == 1,
                      onTap: () => _selectTab(ref, 1),
                    ),
                    _NavItem(
                      icon: Icons.assignment_turned_in_rounded,
                      label: 'Requirements',
                      selected: currentIndex == 2,
                      onTap: () => _selectTab(ref, 2),
                    ),
                    _NavItem(
                      icon: Icons.badge_rounded,
                      label: 'Profile',
                      selected: currentIndex == 3,
                      onTap: () => _selectTab(ref, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (showTour) const IntyTourOverlay(),
      ],
    );
  }

  void _selectTab(WidgetRef ref, int index) {
    HapticFeedback.selectionClick();
    ref.read(navIndexProvider.notifier).setIndex(index);
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: selected
                ? (context.isDark
                    ? context.accent.withValues(alpha: 0.2)
                    : context.accentSoft)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: selected
                ? Border.all(color: context.accent, width: 2)
                : Border.all(color: Colors.transparent, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 24,
                color: selected ? context.accent : context.mutedText,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? (context.isDark
                          ? context.accentLight
                          : context.accentShadow)
                      : context.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
