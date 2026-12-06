import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_colors.dart';

class UpdateCheckerService {
  static bool _isDialogShowing = false;

  /// Compares [latest] against [current] using semantic versioning.
  /// Returns true if [latest] is strictly greater than [current].
  static bool isNewerVersion(String latest, String current) {
    String cleanVersion(String v) {
      var s = v.trim();
      if (s.startsWith('v') || s.startsWith('V')) {
        s = s.substring(1);
      }
      if (s.contains('+')) {
        s = s.split('+').first;
      }
      return s;
    }

    final latestParts = cleanVersion(latest)
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    final currentParts = cleanVersion(current)
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();

    final maxLen = latestParts.length > currentParts.length
        ? latestParts.length
        : currentParts.length;

    for (var i = 0; i < maxLen; i++) {
      final l = i < latestParts.length ? latestParts[i] : 0;
      final c = i < currentParts.length ? currentParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }

  /// Checks Firestore `farm_settings/main_settings` for available APK updates.
  /// If a newer version is found, presents an update dialog to the user.
  static Future<void> checkForUpdate(BuildContext context) async {
    if (_isDialogShowing) return;
    if (Firebase.apps.isEmpty) return;

    try {
      // 1. Fetch global settings document from Firestore
      final settingsDoc = await FirebaseFirestore.instance
          .collection('farm_settings')
          .doc('main_settings')
          .get();

      if (!settingsDoc.exists || settingsDoc.data() == null) {
        return;
      }

      final data = settingsDoc.data()!;

      // 2. Read update configuration fields safely
      final latestVersion = (data['latestCustomerVersion'] as String?)?.trim() ?? '';
      final updateUrl = (data['customerUpdateUrl'] as String?)?.trim() ?? '';
      final forceUpdate = (data['forceCustomerUpdate'] as bool?) ?? false;
      final updateNotes = (data['customerUpdateNotes'] as String?)?.trim();

      if (latestVersion.isEmpty || updateUrl.isEmpty) {
        return;
      }

      // 3. Obtain current app version
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      // 4. Compare semantic versions
      if (!isNewerVersion(latestVersion, currentVersion)) {
        return;
      }

      if (!context.mounted) return;

      // 5. Present Update Dialog
      _isDialogShowing = true;
      await showDialog(
        context: context,
        barrierDismissible: !forceUpdate,
        builder: (ctx) {
          return PopScope(
            canPop: !forceUpdate,
            child: AlertDialog(
              backgroundColor: const Color(0xFF16264C),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: Color(0x33C59B27), width: 1.2),
              ),
              title: Row(
                children: [
                  const Icon(
                    Icons.system_update_rounded,
                    color: AppColors.darkPrimaryGold,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'New App Update Available (v$latestVersion)',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (updateNotes != null && updateNotes.isNotEmpty)
                        ? updateNotes
                        : 'A newer version of Wimalasooriya Farms is ready. Update now for the latest features and improvements.',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  if (forceUpdate) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x33DC2626),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFDC2626),
                          width: 0.8,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: Color(0xFFFCA5A5),
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'This update is required to continue using the app.',
                              style: TextStyle(
                                color: Color(0xFFFCA5A5),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                if (!forceUpdate)
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text(
                      'Later',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkPrimaryGold,
                    foregroundColor: const Color(0xFF0B1B3D),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    try {
                      final uri = Uri.parse(updateUrl);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    } catch (e) {
                      debugPrint('Could not launch update URL: $e');
                    }
                  },
                  child: const Text(
                    'Update Now',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      debugPrint('Error checking for updates: $e');
    } finally {
      _isDialogShowing = false;
    }
  }
}
