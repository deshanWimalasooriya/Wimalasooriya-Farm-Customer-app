import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_snackbar.dart';

class PhoneCallHelper {
  PhoneCallHelper._();

  /// Sanitizes whitespace, dashes, parentheses, and other symbols while
  /// preserving digits and an optional leading `+`.
  static String sanitizePhoneNumber(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final hasLeadingPlus = trimmed.startsWith('+');
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return '';
    return hasLeadingPlus ? '+$digitsOnly' : digitsOnly;
  }

  /// Reads `contactNumber` dynamically from `farm_settings/main_settings`,
  /// validates it, and opens the native Phone Dialer without requesting
  /// dangerous runtime `CALL_PHONE` permissions.
  static Future<void> callFarm(BuildContext context) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('farm_settings')
          .doc('main_settings')
          .get();

      final rawNumber = doc.data()?['contactNumber']?.toString() ?? '';
      final cleanedNumber = sanitizePhoneNumber(rawNumber);

      if (cleanedNumber.isEmpty) {
        if (context.mounted) {
          AppSnackBar.showInfo(context, 'Farm phone number not available');
        }
        return;
      }

      final uri = Uri(scheme: 'tel', path: cleanedNumber);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        AppSnackBar.showError(
          context,
          'Could not open phone dialer on this device.',
        );
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackBar.showError(
          context,
          'Unable to place call right now. Please try again.',
        );
      }
    }
  }
}
