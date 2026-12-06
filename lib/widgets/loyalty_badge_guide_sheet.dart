import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/farm_models.dart';
import '../screens/support_chat_screen.dart';
import '../utils/loyalty_helper.dart';
import 'loyalty_badge_icon.dart';

class LoyaltyBadgeGuideSheet extends StatelessWidget {
  final AppUser user;

  const LoyaltyBadgeGuideSheet({
    super.key,
    required this.user,
  });

  static Future<void> show(BuildContext context, {required AppUser user}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LoyaltyBadgeGuideSheet(user: user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formatter = NumberFormat('#,###');
    final lifetimeEggs = user.lifetimeEggsPurchased;
    final currentTier = LoyaltyHelper.resolveDisplayTier(
      rawTier: user.loyaltyTier,
      lifetimeEggsPurchased: lifetimeEggs,
    );
    final nextTier = LoyaltyHelper.nextTierSpec(currentTier);
    final progress = LoyaltyHelper.progressToNextTier(
      currentTier: currentTier,
      lifetimeEggsPurchased: lifetimeEggs,
    );

    final sheetBg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final surfaceBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final bodyColor = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.90,
      ),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: borderColor, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle & Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 14, 10),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF166534).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: Color(0xFF22C55E),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Loyalty & Badge Guide',
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Lifetime total: ${formatter.format(lifetimeEggs)} eggs purchased',
                            style: TextStyle(
                              color: bodyColor,
                              fontSize: 12,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close_rounded, color: bodyColor),
                      tooltip: 'Close',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: borderColor),

          // Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Section A: How It Works
                  Text(
                    'HOW IT WORKS',
                    style: TextStyle(
                      color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: surfaceBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      children: [
                        _HowItWorksStep(
                          stepNumber: '1',
                          title: 'Order Eggs & Earn Points',
                          description:
                              'Every completed purchase earns 1 Loyalty Point per egg.',
                          isDark: isDark,
                        ),
                        const SizedBox(height: 12),
                        _HowItWorksStep(
                          stepNumber: '2',
                          title: 'Unlock Higher Badges',
                          description:
                              'Your badge upgrades automatically as your Lifetime Eggs Purchased grows — badges never downgrade.',
                          isDark: isDark,
                        ),
                        const SizedBox(height: 12),
                        _HowItWorksStep(
                          stepNumber: '3',
                          title: 'Fill Your Egg Bag',
                          description:
                              'Earn 1 Free Egg for every 100 eggs purchased. Leftover eggs (e.g., 30-egg trays) safely carry over toward the next 100, and free eggs can be claimed anytime.',
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section B: All 4 Badge Tiers
                  Text(
                    'EXECUTIVE BADGE TIERS',
                    style: TextStyle(
                      color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF166534),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...LoyaltyHelper.achievableTiers.map((spec) {
                    final isCurrent = currentTier == spec.tier;
                    final isUnlocked = currentTier.index > spec.tier.index;
                    final isLocked = currentTier.index < spec.tier.index;
                    final remaining = LoyaltyHelper.eggsRemainingToTier(
                      targetTier: spec,
                      lifetimeEggsPurchased: lifetimeEggs,
                    );
                    final remainingToNext = nextTier != null
                        ? LoyaltyHelper.eggsRemainingToTier(
                            targetTier: nextTier,
                            lifetimeEggsPurchased: lifetimeEggs,
                          )
                        : 0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? (isDark
                                ? const Color(0xFF112A24)
                                : const Color(0xFFF0FDF4))
                            : surfaceBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isCurrent
                              ? const Color(0xFF22C55E)
                              : borderColor,
                          width: isCurrent ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LoyaltyBadgeIcon(
                            tierName: spec.keyName,
                            size: LoyaltyBadgeSize.large,
                            isLocked: isLocked,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '${spec.displayName} • ${spec.subtitle}',
                                      style: TextStyle(
                                        color: titleColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (isUnlocked)
                                      _StatusPill(
                                        label: 'Unlocked ✓',
                                        bgColor: const Color(0xFF166534)
                                            .withValues(alpha: 0.18),
                                        textColor: isDark
                                            ? const Color(0xFF86EFAC)
                                            : const Color(0xFF166534),
                                        borderColor: const Color(0xFF22C55E)
                                            .withValues(alpha: 0.45),
                                      )
                                    else if (isCurrent)
                                      _StatusPill(
                                        label: 'Current Tier',
                                        bgColor: const Color(0xFF166534),
                                        textColor: Colors.white,
                                        borderColor: const Color(0xFF22C55E),
                                      )
                                    else
                                      _StatusPill(
                                        label:
                                            'Locked • ${formatter.format(remaining)} eggs to go',
                                        bgColor: isDark
                                            ? Colors.white.withValues(alpha: 0.06)
                                            : const Color(0xFFE2E8F0),
                                        textColor: isDark
                                            ? const Color(0xFF94A3B8)
                                            : const Color(0xFF475569),
                                        borderColor: borderColor,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${spec.eggRangeLabel}  (${spec.trayEstimateLabel})',
                                  style: TextStyle(
                                    color: bodyColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                if (isCurrent) ...[
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 6,
                                      backgroundColor: isDark
                                          ? Colors.white12
                                          : const Color(0xFFDCFCE7),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF22C55E),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    nextTier != null
                                        ? '${formatter.format(remainingToNext)} more eggs to unlock ${nextTier.displayName}'
                                        : 'Top Tier Unlocked — Platinum Member',
                                    style: TextStyle(
                                      color: isDark
                                          ? const Color(0xFF86EFAC)
                                          : const Color(0xFF166534),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 10),

                  // Section C: Egg Bag Carry-Over Example
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF16264C).withValues(alpha: 0.7)
                          : const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFF166534).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.shopping_bag_outlined,
                          color: Color(0xFF22C55E),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Egg Bag Carry-Over Example',
                                style: TextStyle(
                                  color: titleColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Buy 60 eggs today + 40 eggs next week = 100 eggs → 1 Free Egg automatically added to your Egg Bag.',
                                style: TextStyle(
                                  color: bodyColor,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Footer Support Chat Quick Action
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SupportChatScreen(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? const Color(0xFF86EFAC)
                            : const Color(0xFF166534),
                        side: BorderSide(
                          color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.support_agent_rounded, size: 19),
                      label: const Text(
                        'Questions? Open Support Chat',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String description;
  final bool isDark;

  const _HowItWorksStep({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF166534),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            stepNumber,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;
  final Color borderColor;

  const _StatusPill({
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 0.9),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
