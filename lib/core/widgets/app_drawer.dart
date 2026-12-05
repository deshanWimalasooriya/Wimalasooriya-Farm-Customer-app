import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/theme_provider.dart';
import '../../providers/farm_providers.dart';
import '../../screens/customer_history_screen.dart';
import '../../screens/customer_map_screen.dart';
import '../../screens/support_chat_screen.dart';
import '../../screens/user_profile_screen.dart';
import '../../screens/login_screen.dart';
import '../../utils/phone_call_helper.dart';

class AppDrawer extends ConsumerWidget {
  final VoidCallback? onLogout;
  final String currentRoute;

  const AppDrawer({
    super.key,
    this.onLogout,
    this.currentRoute = 'home',
  });

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16264C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Confirm Logout',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to log out of your customer account?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('LOGOUT', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', false);
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
      ref.invalidate(authUserProvider);
      ref.invalidate(currentUserStreamProvider);

      if (onLogout != null) {
        onLogout!();
      } else if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => LoginScreen(
              onLoginSuccess: () {},
            ),
          ),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final userAsync = ref.watch(currentUserStreamProvider);
    final user = userAsync.value;

    final customerName = (user != null && user.name.trim().isNotEmpty)
        ? user.name.trim()
        : (FirebaseAuth.instance.currentUser?.displayName ?? 'Customer');

    final shopName = (user != null && user.shopName != null && user.shopName!.trim().isNotEmpty)
        ? user.shopName!.trim()
        : 'Wimalasooriya Farm Customer';

    final email = (user != null && user.email.trim().isNotEmpty)
        ? user.email.trim()
        : (FirebaseAuth.instance.currentUser?.email ?? '');

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF0B1B3D) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Customer Profile Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.6, -0.6),
                  radius: 1.2,
                  colors: [
                    Color(0xFF0F2656),
                    Color(0xFF0B1B3D),
                    Color(0xFF071229),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.darkPrimaryGold, width: 2),
                        ),
                        child: ClipOval(
                          child: Image.asset(AppAssets.logo, fit: BoxFit.cover),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.darkPrimaryGold, width: 1),
                          color: const Color(0x1FD4AF37),
                        ),
                        child: const Text(
                          'Customer',
                          style: TextStyle(
                            color: AppColors.darkPrimaryGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    customerName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    shopName,
                    style: const TextStyle(
                      color: AppColors.darkPrimaryGold,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (email.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            const Divider(color: Color(0x22FFFFFF), height: 1),

            // Customer Navigation Links
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _CustomerDrawerTile(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Place Order',
                    isSelected: currentRoute == 'home',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'home') {
                        Navigator.popUntil(context, (route) => route.isFirst);
                      }
                    },
                  ),
                  _CustomerDrawerTile(
                    icon: Icons.receipt_long_outlined,
                    label: 'My Orders',
                    isSelected: currentRoute == 'history',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'history') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CustomerHistoryScreen()),
                        );
                      }
                    },
                  ),
                  _CustomerDrawerTile(
                    icon: Icons.location_on_outlined,
                    label: 'Shop Location & GPS',
                    isSelected: currentRoute == 'map',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'map') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CustomerMapScreen()),
                        );
                      }
                    },
                  ),
                  _CustomerDrawerTile(
                    icon: Icons.person_outline_rounded,
                    label: 'My Profile',
                    isSelected: currentRoute == 'profile',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'profile') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UserProfileScreen()),
                        );
                      }
                    },
                  ),
                  _CustomerDrawerTile(
                    icon: Icons.support_agent_rounded,
                    label: 'Support Chat',
                    isSelected: currentRoute == 'support',
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'support') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SupportChatScreen()),
                        );
                      }
                    },
                  ),
                  _CustomerDrawerTile(
                    icon: Icons.call_rounded,
                    label: 'Call Farm',
                    isSelected: false,
                    isDark: isDark,
                    onTap: () {
                      final navigatorContext = Navigator.of(context).context;
                      Navigator.pop(context);
                      PhoneCallHelper.callFarm(navigatorContext);
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Logout Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _handleLogout(context, ref);
                },
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  child: Row(
                    children: [
                      Icon(Icons.logout_rounded, color: Color(0xFFEF4444), size: 24),
                      SizedBox(width: 14),
                      Text(
                        'LOG OUT',
                        style: TextStyle(
                          color: Color(0xFFEF4444),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerDrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _CustomerDrawerTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final selectedBg = isDark ? const Color(0x33C59B27) : const Color(0x15C59B27);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? selectedBg : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: AppColors.darkPrimaryGold,
          size: 22,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? AppColors.darkPrimaryGold : titleColor,
          ),
        ),
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
        onTap: onTap,
      ),
    );
  }
}
