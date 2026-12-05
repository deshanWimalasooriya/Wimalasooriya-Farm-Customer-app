import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/farm_models.dart';
import '../screens/user_profile_screen.dart';
import '../utils/loyalty_helper.dart';
import 'loyalty_badge_icon.dart';

/// Sleek, single-row Home summary strip showing current Loyalty Tier & Egg Bag balance.
/// Tapping navigates directly to the Customer Profile screen for full loyalty & claim controls.
class LoyaltyQuickRewardsStrip extends StatelessWidget {
  final AppUser user;
  final VoidCallback? onTap;

  const LoyaltyQuickRewardsStrip({
    super.key,
    required this.user,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formatter = NumberFormat('#,###');

    final displayTier = LoyaltyHelper.resolveDisplayTier(
      rawTier: user.loyaltyTier,
      lifetimeEggsPurchased: user.lifetimeEggsPurchased,
    );
    final tierSpec = LoyaltyHelper.specForTier(displayTier);

    final bgColor = isDark ? const Color(0xFF0F222D) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final emeraldAccent =
        isDark ? const Color(0xFF22C55E) : const Color(0xFF166534);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ??
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserProfileScreen()),
              );
            },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: bgColor,
            gradient: isDark
                ? const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFF112924), Color(0xFF0F172A)],
                  )
                : const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFFFFFFFF), Color(0xFFF0FDF4)],
                  ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.14 : 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Left side: small metallic badge + tier name
              Expanded(
                child: Row(
                  children: [
                    LoyaltyBadgeIcon(
                      tierName: tierSpec.keyName,
                      size: LoyaltyBadgeSize.small,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        tierSpec.displayName,
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Right side: egg bag count + subtle chevron
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: emeraldAccent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: emeraldAccent.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.egg_alt_outlined,
                      size: 13,
                      color: emeraldAccent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Egg Bag: ${formatter.format(user.eggBagBalance)}',
                      style: TextStyle(
                        color: emeraldAccent,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: mutedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
