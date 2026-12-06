import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/farm_models.dart';
import '../providers/farm_providers.dart';
import '../utils/app_snackbar.dart';
import '../utils/loyalty_helper.dart';
import 'loyalty_badge_guide_sheet.dart';
import 'loyalty_badge_icon.dart';

/// Executive Loyalty Status Card + Egg Bag Card + Anytime Claim Flow + Live Claim History.
class LoyaltyAndEggBagSection extends ConsumerStatefulWidget {
  final AppUser user;

  const LoyaltyAndEggBagSection({
    super.key,
    required this.user,
  });

  @override
  ConsumerState<LoyaltyAndEggBagSection> createState() =>
      _LoyaltyAndEggBagSectionState();
}

class _LoyaltyAndEggBagSectionState
    extends ConsumerState<LoyaltyAndEggBagSection> {
  bool _showAllHistory = false;

  Future<void> _openClaimDialog(BuildContext context, AppUser user) async {
    final maxClaimable = user.eggBagBalance;
    if (maxClaimable <= 0) return;

    final controller = TextEditingController(text: '1');
    int selectedCount = 1;
    bool isSubmitting = false;
    String? inlineError;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: !isSubmitting,
        builder: (dialogCtx) {
          final isDark = Theme.of(dialogCtx).brightness == Brightness.dark;
          final dialogBg = isDark ? const Color(0xFF0F172A) : Colors.white;
          final surfaceBg =
              isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
          final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
          final subColor =
              isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

          return StatefulBuilder(
            builder: (ctx, setDialogState) {
              void updateCount(int next) {
                final clamped = next.clamp(1, maxClaimable);
                selectedCount = clamped;
                controller.value = TextEditingValue(
                  text: clamped.toString(),
                  selection:
                      TextSelection.collapsed(offset: clamped.toString().length),
                );
                inlineError = null;
                setDialogState(() {});
              }

              return PopScope(
                canPop: !isSubmitting,
                child: AlertDialog(
                  backgroundColor: dialogBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                    ),
                  ),
                  titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  title: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF166534).withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.shopping_bag_rounded,
                          color: Color(0xFF22C55E),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Claim Free Eggs',
                          style: TextStyle(
                            color: titleColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  content: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: SizedBox(
                      width: double.maxFinite,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Available in your Egg Bag: $maxClaimable free egg${maxClaimable == 1 ? '' : 's'}',
                            style: TextStyle(
                              color: subColor,
                              fontSize: 13,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _DialogStepButton(
                                icon: Icons.remove_rounded,
                                enabled: !isSubmitting && selectedCount > 1,
                                isDark: isDark,
                                onTap: () => updateCount(selectedCount - 1),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: controller,
                                  enabled: !isSubmitting,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  style: TextStyle(
                                    color: titleColor,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: surfaceBg,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 10,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: isDark
                                            ? Colors.white12
                                            : const Color(0xFFCBD5E1),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF22C55E),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    final parsed = int.tryParse(val.trim());
                                    if (parsed == null) {
                                      selectedCount = 0;
                                      inlineError =
                                          'Enter a number between 1 and $maxClaimable';
                                    } else if (parsed < 1 ||
                                        parsed > maxClaimable) {
                                      selectedCount = parsed;
                                      inlineError =
                                          'Must be between 1 and $maxClaimable';
                                    } else {
                                      selectedCount = parsed;
                                      inlineError = null;
                                    }
                                    setDialogState(() {});
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              _DialogStepButton(
                                icon: Icons.add_rounded,
                                enabled:
                                    !isSubmitting && selectedCount < maxClaimable,
                                isDark: isDark,
                                onTap: () => updateCount(selectedCount + 1),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: isSubmitting
                                  ? null
                                  : () => updateCount(maxClaimable),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF22C55E),
                                visualDensity: VisualDensity.compact,
                              ),
                              icon: const Icon(Icons.select_all_rounded, size: 16),
                              label: Text(
                                'Claim All ($maxClaimable)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                          if (inlineError != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              inlineError!,
                              style: const TextStyle(
                                color: Color(0xFFEF4444),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: isSubmitting
                          ? null
                          : () => Navigator.pop(dialogCtx),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: subColor),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF166534),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: isSubmitting ||
                              selectedCount < 1 ||
                              selectedCount > maxClaimable
                          ? null
                          : () async {
                              setDialogState(() {
                                isSubmitting = true;
                                inlineError = null;
                              });
                              try {
                                final authUid = Firebase.apps.isNotEmpty
                                    ? (FirebaseAuth.instance.currentUser?.uid ??
                                        user.uid)
                                    : user.uid;
                                final db = ref.read(databaseServiceProvider);
                                await db.claimEggBag(
                                  uid: authUid,
                                  customerName: user.shopNameOrName,
                                  claimCount: selectedCount,
                                );
                                if (dialogCtx.mounted) {
                                  Navigator.pop(dialogCtx);
                                }
                                if (context.mounted) {
                                  AppSnackBar.showSuccess(
                                    context,
                                    'Claim request for $selectedCount free egg${selectedCount == 1 ? '' : 's'} submitted!',
                                  );
                                }
                              } on FirebaseException catch (e) {
                                debugPrint(
                                  '[EggBagClaim] Dialog FirebaseException (${e.code}): ${e.message}',
                                );
                                final friendly = e.code == 'permission-denied'
                                    ? 'Permission denied by Firestore rules. Please contact farm support or try again.'
                                    : 'Unable to submit claim (${e.code}). Please try again.';
                                if (dialogCtx.mounted) {
                                  setDialogState(() {
                                    isSubmitting = false;
                                    inlineError = friendly;
                                  });
                                }
                                if (context.mounted) {
                                  AppSnackBar.showError(context, friendly);
                                }
                              } catch (e) {
                                debugPrint('[EggBagClaim] Dialog error: $e');
                                final friendly = e
                                    .toString()
                                    .replaceFirst('Exception: ', '');
                                if (dialogCtx.mounted) {
                                  setDialogState(() {
                                    isSubmitting = false;
                                    inlineError = friendly;
                                  });
                                }
                                if (context.mounted) {
                                  AppSnackBar.showError(
                                    context,
                                    'Could not complete claim. Please check your connection and try again.',
                                  );
                                }
                              }
                            },
                      child: isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Confirm Claim',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formatter = NumberFormat('#,###');
    final user = widget.user;

    final displayTier = LoyaltyHelper.resolveDisplayTier(
      rawTier: user.loyaltyTier,
      lifetimeEggsPurchased: user.lifetimeEggsPurchased,
    );
    final tierSpec = LoyaltyHelper.specForTier(displayTier);
    final nextSpec = LoyaltyHelper.nextTierSpec(displayTier);
    final progress = LoyaltyHelper.progressToNextTier(
      currentTier: displayTier,
      lifetimeEggsPurchased: user.lifetimeEggsPurchased,
    );
    final remainingEggs = nextSpec != null
        ? LoyaltyHelper.eggsRemainingToTier(
            targetTier: nextSpec,
            lifetimeEggsPurchased: user.lifetimeEggsPurchased,
          )
        : 0;

    final claimsAsync = ref.watch(customerEggBagClaimsStreamProvider);
    final claims = claimsAsync.value ?? const <EggBagClaim>[];
    final pendingClaims = claims.where((c) => c.isPending).toList();
    final pendingTotalEggs =
        pendingClaims.fold<int>(0, (total, c) => total + c.claimedCount);

    final cardBg = isDark ? const Color(0xFF0F222D) : Colors.white;
    final cardBorder = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final emeraldAccent =
        isDark ? const Color(0xFF22C55E) : const Color(0xFF166534);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Executive Loyalty Status Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            gradient: isDark
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF112924), Color(0xFF0F172A)],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFFFFF), Color(0xFFF0FDF4)],
                  ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cardBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Card Header + "How to Earn" pill
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'LOYALTY REWARDS',
                      style: TextStyle(
                        color: emeraldAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.9,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => LoyaltyBadgeGuideSheet.show(context, user: user),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: emeraldAccent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: emeraldAccent.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: emeraldAccent,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'How to Earn',
                            style: TextStyle(
                              color: emeraldAccent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Badge Icon + Tier Name + Points
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  LoyaltyBadgeIcon(
                    tierName: tierSpec.keyName,
                    size: LoyaltyBadgeSize.medium,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${tierSpec.displayName} Tier',
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tierSpec.subtitle,
                          style: TextStyle(
                            color: mutedColor,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatter.format(user.loyaltyPoints),
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        'Loyalty Pts',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Metrics Row
              Wrap(
                spacing: 12,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    'Lifetime Eggs: ${formatter.format(user.lifetimeEggsPurchased)}',
                    style: TextStyle(
                      color: titleColor.withValues(alpha: 0.88),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    nextSpec != null
                        ? 'Next: ${nextSpec.displayName}'
                        : 'Max Tier Reached',
                    style: TextStyle(
                      color: emeraldAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Smooth Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor:
                      isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation<Color>(emeraldAccent),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                nextSpec != null
                    ? '${formatter.format(remainingEggs)} more egg${remainingEggs == 1 ? '' : 's'} to unlock ${nextSpec.displayName}'
                    : 'Top Tier Unlocked — Platinum Member',
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Egg Bag Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF16264C) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cardBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: emeraldAccent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: emeraldAccent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(
                      Icons.egg_alt_outlined,
                      color: emeraldAccent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Egg Bag',
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '1 free egg per 100 eggs purchased',
                          style: TextStyle(
                            color: mutedColor,
                            fontSize: 11.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatter.format(user.eggBagBalance),
                        style: TextStyle(
                          color: emeraldAccent,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        'Claimable',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Carry-over progress
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Carry-over toward next free egg',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${user.eggBagCarryOver} / 100 eggs',
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (user.eggBagCarryOver / 100).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor:
                      isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation<Color>(emeraldAccent),
                ),
              ),
              const SizedBox(height: 12),

              // Lifetime claimed + Claim Eggs Button
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Total claimed: ${formatter.format(user.totalEggBagClaimed)} eggs',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: user.eggBagBalance > 0
                        ? () => _openClaimDialog(context, user)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF166534),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFE2E8F0),
                      disabledForegroundColor: isDark
                          ? Colors.white38
                          : const Color(0xFF94A3B8),
                      elevation: user.eggBagBalance > 0 ? 2 : 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.redeem_rounded, size: 17),
                    label: const Text(
                      'Claim Eggs',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              // Pending claims banner
              if (pendingClaims.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.hourglass_top_rounded,
                        size: 16,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You have ${formatter.format(pendingTotalEggs)} claimed free egg${pendingTotalEggs == 1 ? '' : 's'} queued for delivery/pickup',
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFFDE68A)
                                : const Color(0xFF92400E),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Live Claim History
              if (claims.isNotEmpty) ...[
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent Egg Bag Claims',
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (claims.length > 3)
                      InkWell(
                        onTap: () =>
                            setState(() => _showAllHistory = !_showAllHistory),
                        child: Text(
                          _showAllHistory
                              ? 'Show Less'
                              : 'Show All (${claims.length})',
                          style: TextStyle(
                            color: emeraldAccent,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ...(_showAllHistory ? claims : claims.take(3)).map((claim) {
                  return _ClaimHistoryTile(
                    claim: claim,
                    isDark: isDark,
                    formatter: formatter,
                  );
                }),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ClaimHistoryTile extends StatelessWidget {
  final EggBagClaim claim;
  final bool isDark;
  final NumberFormat formatter;

  const _ClaimHistoryTile({
    required this.claim,
    required this.isDark,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final isFulfilled = claim.isFulfilled;
    final statusColor =
        isFulfilled ? const Color(0xFF22C55E) : const Color(0xFFF59E0B);
    final requestedStr = claim.createdAt != null
        ? DateFormat('dd MMM yyyy, hh:mm a').format(claim.createdAt!)
        : 'Just now';
    final fulfilledStr = claim.fulfilledAt != null
        ? DateFormat('dd MMM yyyy').format(claim.fulfilledAt!)
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0B1B3D) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatter.format(claim.claimedCount)} Free Egg${claim.claimedCount == 1 ? '' : 's'}',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                ),
                child: Text(
                  isFulfilled ? 'Fulfilled' : 'Pending',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isFulfilled
                ? (fulfilledStr != null
                    ? 'Handed over on $fulfilledStr'
                    : 'Handed over by farm team')
                : 'Waiting for farm confirmation • Requested $requestedStr',
            style: TextStyle(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _DialogStepButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final bool isDark;
  final VoidCallback onTap;

  const _DialogStepButton({
    required this.icon,
    required this.enabled,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 42,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? Colors.white12 : const Color(0xFFCBD5E1),
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled
              ? (isDark ? Colors.white : const Color(0xFF0F172A))
              : const Color(0xFF64748B),
        ),
      ),
    );
  }
}
