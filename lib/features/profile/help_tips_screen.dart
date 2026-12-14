import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/constants.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';
import 'package:sprout/shared/chunky_card.dart';
import 'package:sprout/shared/mascot_bubble.dart';

/// Help, FAQs, and daily OJT tips featuring [AppAssets.intyThinking].
class HelpTipsScreen extends StatelessWidget {
  const HelpTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final todayTip = AppUtils.tipOfTheDay();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tips & Help'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          MascotBubble(
            assetPath: AppAssets.intyThinking,
            title: 'Inty\'s Tip of the Day',
            message: todayTip,
            bubbleColor: context.isDark
                ? AppColors.darkSurface
                : AppColors.amberSoft,
          ),
          const SizedBox(height: 20),
          Text(
            'How Sprout Gamification Works',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          const _FaqCard(
            question: 'How do I earn XP?',
            answer:
                'You earn +${AppConstants.xpPerHourLogged} XP per OJT hour logged, +${AppConstants.xpPerJournalEntry} XP for every daily journal entry, +${AppConstants.xpPerDocumentSubmitted} XP when submitting a requirement, and +${AppConstants.xpPerDocumentApproved} XP when it\'s approved!',
          ),
          const SizedBox(height: 10),
          const _FaqCard(
            question: 'How do streaks work?',
            answer:
                'Every consecutive day you record a clock-out session or daily journal keeps your flame alive. Reach 7 days in a row to unlock the 1 Week Streak badge!',
          ),
          const SizedBox(height: 10),
          const _FaqCard(
            question: 'What are the Sprout ranks?',
            answer:
                'Start as a Seedling (0 XP), grow into a Sprout (300 XP), rise to a Sapling (900 XP), and become a full-grown Tree at 1,800+ XP!',
          ),
          const SizedBox(height: 20),
          Text(
            'More OJT Survival Tips',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          ...AppConstants.dailyTips.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ChunkyCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${entry.key + 1}',
                            style: const TextStyle(
                              color: AppColors.primaryShadow,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return ChunkyCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Text(
            question,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          children: [
            Text(
              answer,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.mutedText,
                    height: 1.45,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
