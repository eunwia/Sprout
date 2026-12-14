import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/constants.dart';
import 'package:sprout/core/shop_catalog.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/data/models/student_profile.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/chunky_card.dart';

/// Playful Duolingo-style Sprout Shop where students exchange Leaf Coins
/// (earned from XP without lowering their Level or Rank) for Streak Freezes,
/// app accent themes, Student ID card lanyards, and Inty mascot poses.
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  ShopCategory? _selectedCategory;

  Future<void> _handleItemAction(
    ShopItem item,
    StudentProfile profile,
    int coins,
  ) async {
    HapticFeedback.mediumImpact();
    final notifier = ref.read(profileProvider.notifier);

    if (item.category == ShopCategory.powerUp) {
      if (profile.streakFreezes >= ShopCatalog.maxStreakFreezes) {
        _showSnack('You already have the max (${ShopCatalog.maxStreakFreezes}) Streak Freezes!');
        return;
      }
      if (coins < item.cost) {
        _showSnack('Need ${item.cost - coins} more Leaf Coins — log hours or journals to earn XP!');
        return;
      }
      final ok = await notifier.purchaseShopItem(item, coins);
      if (ok && mounted) {
        _showSnack('Streak Freeze equipped! Your streak is protected.');
      }
      return;
    }

    if (profile.ownsShopItem(item)) {
      if (profile.isShopItemEquipped(item)) return;
      await notifier.equipShopItem(item);
      if (mounted) {
        _showSnack('Equipped ${item.title}!');
      }
      return;
    }

    if (coins < item.cost) {
      _showSnack('Need ${item.cost - coins} more Leaf Coins to unlock ${item.title}.');
      return;
    }

    final ok = await notifier.purchaseShopItem(item, coins);
    if (ok && mounted) {
      _showSnack('Unlocked & equipped ${item.title}!');
    }
  }

  void _showSnack(String message) {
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
            message,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final coins = ref.watch(leafCoinsProvider);
    final totalXp = ref.watch(totalXpProvider);

    final sections = <({ShopCategory category, String title, IconData icon})>[
      (
        category: ShopCategory.powerUp,
        title: 'Power-Ups',
        icon: Icons.ac_unit_rounded,
      ),
      (
        category: ShopCategory.accentTheme,
        title: 'App Accent Themes',
        icon: Icons.palette_rounded,
      ),
      (
        category: ShopCategory.idTheme,
        title: 'Student ID Lanyards',
        icon: Icons.badge_rounded,
      ),
      (
        category: ShopCategory.mascot,
        title: 'Inty Mascot Poses',
        icon: Icons.cruelty_free_rounded,
      ),
    ];

    final visibleSections = _selectedCategory == null
        ? sections
        : sections.where((s) => s.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sprout Shop'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: _CoinPill(coins: coins),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Leaf Coins Wallet Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.accent,
                  context.accentShadow,
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: context.accentShadow, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: context.accentShadow,
                  offset: const Offset(0, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    color: AppColors.textPrimary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$coins Leaf Coins',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${AppConstants.xpPerLeafCoin} XP = 1 Leaf Coin ($totalXp XP earned). Spending never lowers your Level or Rank!',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Category filter bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _selectedCategory == null,
                  onTap: () => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Power-Ups',
                  selected: _selectedCategory == ShopCategory.powerUp,
                  onTap: () =>
                      setState(() => _selectedCategory = ShopCategory.powerUp),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Accents',
                  selected: _selectedCategory == ShopCategory.accentTheme,
                  onTap: () => setState(
                    () => _selectedCategory = ShopCategory.accentTheme,
                  ),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'ID Cards',
                  selected: _selectedCategory == ShopCategory.idTheme,
                  onTap: () =>
                      setState(() => _selectedCategory = ShopCategory.idTheme),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Mascots',
                  selected: _selectedCategory == ShopCategory.mascot,
                  onTap: () =>
                      setState(() => _selectedCategory = ShopCategory.mascot),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          for (final section in visibleSections) ...[
            Row(
              children: [
                Icon(section.icon, color: context.accent, size: 22),
                const SizedBox(width: 8),
                Text(
                  section.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...ShopCatalog.byCategory(section.category).map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ShopItemCard(
                  item: item,
                  profile: profile,
                  coins: coins,
                  onAction: () => _handleItemAction(item, profile, coins),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _ShopItemCard extends StatelessWidget {
  const _ShopItemCard({
    required this.item,
    required this.profile,
    required this.coins,
    required this.onAction,
  });

  final ShopItem item;
  final StudentProfile profile;
  final int coins;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final isPowerUp = item.category == ShopCategory.powerUp;
    final owned = profile.ownsShopItem(item);
    final equipped = profile.isShopItemEquipped(item);
    final maxedFreezes =
        isPowerUp && profile.streakFreezes >= ShopCatalog.maxStreakFreezes;
    final canAfford = coins >= item.cost;

    final String buttonLabel;
    final ChunkyButtonVariant variant;
    final bool enabled;

    if (isPowerUp) {
      if (maxedFreezes) {
        buttonLabel = 'MAX (${profile.streakFreezes}/${ShopCatalog.maxStreakFreezes})';
        variant = ChunkyButtonVariant.outline;
        enabled = false;
      } else {
        buttonLabel = '${item.cost} COINS';
        variant = ChunkyButtonVariant.sky;
        enabled = canAfford;
      }
    } else if (equipped) {
      buttonLabel = 'EQUIPPED';
      variant = ChunkyButtonVariant.outline;
      enabled = false;
    } else if (owned) {
      buttonLabel = 'EQUIP';
      variant = ChunkyButtonVariant.primary;
      enabled = true;
    } else {
      buttonLabel = '${item.cost} COINS';
      variant = ChunkyButtonVariant.amber;
      enabled = canAfford;
    }

    return ChunkyCard(
      padding: const EdgeInsets.all(14),
      borderColor: equipped ? context.accent : context.cardBorder,
      child: Row(
        children: [
          _ItemPreview(item: item),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    if (isPowerUp)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.sky.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Owned: ${profile.streakFreezes}/${ShopCatalog.maxStreakFreezes}',
                          style: const TextStyle(
                            color: AppColors.sky,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  item.description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                ChunkyButton(
                  label: buttonLabel,
                  variant: variant,
                  height: 40,
                  fontSize: 13,
                  fullWidth: false,
                  onPressed: enabled ? onAction : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemPreview extends StatelessWidget {
  const _ItemPreview({required this.item});

  final ShopItem item;

  @override
  Widget build(BuildContext context) {
    if (item.assetPath != null) {
      return Container(
        width: 64,
        height: 64,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: context.accentSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.accent, width: 2),
        ),
        child: Image.asset(item.assetPath!, fit: BoxFit.contain),
      );
    }

    if (item.category == ShopCategory.idTheme) {
      final start = item.previewColor ?? AppColors.primary;
      final end = item.previewSecondaryColor ?? AppColors.primaryShadow;
      return Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: context.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: start, width: 2.5),
        ),
        child: Column(
          children: [
            Container(
              height: 22,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [start, end]),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(13),
                ),
              ),
              child: Center(
                child: Icon(
                  item.icon ?? Icons.badge_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'ID',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final primary = item.previewColor ?? AppColors.primary;
    final secondary = item.previewSecondaryColor ?? AppColors.primarySoft;
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: secondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary, width: 2.5),
      ),
      child: Icon(
        item.icon ?? Icons.star_rounded,
        color: primary,
        size: 32,
      ),
    );
  }
}

class _CoinPill extends StatelessWidget {
  const _CoinPill({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amber, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.eco_rounded, color: AppColors.amberShadow, size: 16),
          const SizedBox(width: 4),
          Text(
            '$coins',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? context.accent : context.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? context.accentShadow : context.cardBorder,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : context.mutedText,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
