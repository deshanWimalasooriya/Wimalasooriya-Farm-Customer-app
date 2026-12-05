import 'package:flutter/material.dart';

enum LoyaltyTier {
  none,
  bronze,
  silver,
  gold,
  platinum,
}

class LoyaltyTierSpec {
  final LoyaltyTier tier;
  final String keyName;
  final String displayName;
  final String subtitle;
  final int minEggs;
  final int? maxEggs;
  final String eggRangeLabel;
  final String trayEstimateLabel;
  final List<Color> gradientColors;
  final Color borderColor;
  final Color accentColor;
  final Color emblemColor;

  const LoyaltyTierSpec({
    required this.tier,
    required this.keyName,
    required this.displayName,
    required this.subtitle,
    required this.minEggs,
    required this.maxEggs,
    required this.eggRangeLabel,
    required this.trayEstimateLabel,
    required this.gradientColors,
    required this.borderColor,
    required this.accentColor,
    required this.emblemColor,
  });
}

class LoyaltyHelper {
  LoyaltyHelper._();

  static const LoyaltyTierSpec starterSpec = LoyaltyTierSpec(
    tier: LoyaltyTier.none,
    keyName: 'None',
    displayName: 'Starter',
    subtitle: 'New Farm Member',
    minEggs: 0,
    maxEggs: 0,
    eggRangeLabel: '0 eggs',
    trayEstimateLabel: 'Place your first order',
    gradientColors: [Color(0xFF334155), Color(0xFF1E293B), Color(0xFF166534)],
    borderColor: Color(0xFF64748B),
    accentColor: Color(0xFF22C55E),
    emblemColor: Color(0xFFE2E8F0),
  );

  static const LoyaltyTierSpec bronzeSpec = LoyaltyTierSpec(
    tier: LoyaltyTier.bronze,
    keyName: 'Bronze',
    displayName: 'Bronze',
    subtitle: 'Valued Member',
    minEggs: 1,
    maxEggs: 999,
    eggRangeLabel: '1 – 999 eggs',
    trayEstimateLabel: '~1 – 33 trays (30 eggs/tray)',
    gradientColors: [Color(0xFF7C4627), Color(0xFFC68B59), Color(0xFF8F5432)],
    borderColor: Color(0xFFD9A372),
    accentColor: Color(0xFFC68B59),
    emblemColor: Color(0xFFFFF3E6),
  );

  static const LoyaltyTierSpec silverSpec = LoyaltyTierSpec(
    tier: LoyaltyTier.silver,
    keyName: 'Silver',
    displayName: 'Silver',
    subtitle: 'Regular Buyer',
    minEggs: 1000,
    maxEggs: 4999,
    eggRangeLabel: '1,000 – 4,999 eggs',
    trayEstimateLabel: '~34 – 166 trays',
    gradientColors: [Color(0xFF64748B), Color(0xFFE2E8F0), Color(0xFF94A3B8)],
    borderColor: Color(0xFFF1F5F9),
    accentColor: Color(0xFFCBD5E1),
    emblemColor: Color(0xFF1E293B),
  );

  static const LoyaltyTierSpec goldSpec = LoyaltyTierSpec(
    tier: LoyaltyTier.gold,
    keyName: 'Gold',
    displayName: 'Gold',
    subtitle: 'Trusted Partner',
    minEggs: 5000,
    maxEggs: 14999,
    eggRangeLabel: '5,000 – 14,999 eggs',
    trayEstimateLabel: '~167 – 499 trays',
    gradientColors: [Color(0xFF926311), Color(0xFFF3D06B), Color(0xFFB6811E)],
    borderColor: Color(0xFFFDE68A),
    accentColor: Color(0xFFF3D06B),
    emblemColor: Color(0xFF422006),
  );

  static const LoyaltyTierSpec platinumSpec = LoyaltyTierSpec(
    tier: LoyaltyTier.platinum,
    keyName: 'Platinum',
    displayName: 'Platinum',
    subtitle: 'Elite Farm VIP',
    minEggs: 15000,
    maxEggs: null,
    eggRangeLabel: '15,000+ eggs',
    trayEstimateLabel: '500+ trays',
    gradientColors: [Color(0xFF1E293B), Color(0xFFCBD5E1), Color(0xFF475569)],
    borderColor: Color(0xFFE2E8F0),
    accentColor: Color(0xFFE2E8F0),
    emblemColor: Color(0xFF0F172A),
  );

  static const List<LoyaltyTierSpec> achievableTiers = [
    bronzeSpec,
    silverSpec,
    goldSpec,
    platinumSpec,
  ];

  static LoyaltyTier tierFromEggs(int lifetimeEggsPurchased) {
    if (lifetimeEggsPurchased >= 15000) return LoyaltyTier.platinum;
    if (lifetimeEggsPurchased >= 5000) return LoyaltyTier.gold;
    if (lifetimeEggsPurchased >= 1000) return LoyaltyTier.silver;
    if (lifetimeEggsPurchased >= 1) return LoyaltyTier.bronze;
    return LoyaltyTier.none;
  }

  static LoyaltyTier parseTierString(String? rawTier) {
    switch ((rawTier ?? '').trim().toLowerCase()) {
      case 'bronze':
        return LoyaltyTier.bronze;
      case 'silver':
        return LoyaltyTier.silver;
      case 'gold':
        return LoyaltyTier.gold;
      case 'platinum':
        return LoyaltyTier.platinum;
      case 'none':
      case 'starter':
      default:
        return LoyaltyTier.none;
    }
  }

  /// Resolves the effective display tier locally from [lifetimeEggsPurchased]
  /// when the stored [rawTier] is missing or stale, without ever downgrading.
  static LoyaltyTier resolveDisplayTier({
    String? rawTier,
    required int lifetimeEggsPurchased,
  }) {
    final fromEggs = tierFromEggs(lifetimeEggsPurchased);
    final fromString = parseTierString(rawTier);
    return fromEggs.index >= fromString.index ? fromEggs : fromString;
  }

  static LoyaltyTierSpec specForTier(LoyaltyTier tier) {
    switch (tier) {
      case LoyaltyTier.none:
        return starterSpec;
      case LoyaltyTier.bronze:
        return bronzeSpec;
      case LoyaltyTier.silver:
        return silverSpec;
      case LoyaltyTier.gold:
        return goldSpec;
      case LoyaltyTier.platinum:
        return platinumSpec;
    }
  }

  static LoyaltyTierSpec? nextTierSpec(LoyaltyTier current) {
    switch (current) {
      case LoyaltyTier.none:
        return bronzeSpec;
      case LoyaltyTier.bronze:
        return silverSpec;
      case LoyaltyTier.silver:
        return goldSpec;
      case LoyaltyTier.gold:
        return platinumSpec;
      case LoyaltyTier.platinum:
        return null;
    }
  }

  /// Computes progress in [0.0, 1.0] toward the next tier threshold.
  static double progressToNextTier({
    required LoyaltyTier currentTier,
    required int lifetimeEggsPurchased,
  }) {
    final next = nextTierSpec(currentTier);
    if (next == null) return 1.0;

    final currentMin = specForTier(currentTier).minEggs;
    final nextMin = next.minEggs;
    final span = (nextMin - currentMin).clamp(1, 10000000);
    final progressed = (lifetimeEggsPurchased - currentMin).clamp(0, span);
    return progressed / span;
  }

  static int eggsRemainingToTier({
    required LoyaltyTierSpec targetTier,
    required int lifetimeEggsPurchased,
  }) {
    final remaining = targetTier.minEggs - lifetimeEggsPurchased;
    return remaining > 0 ? remaining : 0;
  }
}
