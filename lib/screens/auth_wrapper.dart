import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/farm_providers.dart';
import '../utils/app_snackbar.dart';
import 'splash_screen.dart';
import 'get_started_screen.dart';
import 'login_screen.dart';
import 'customer_home_screen.dart';

class AuthWrapper extends ConsumerStatefulWidget {
  const AuthWrapper({super.key});

  @override
  ConsumerState<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends ConsumerState<AuthWrapper> {
  bool _isInitializing = true;
  bool _isLoggedIn = false;
  bool _hasSeenGetStarted = false;
  bool _deniedNoticeShown = false;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedAuth = prefs.getBool('is_logged_in') ?? false;
    final firebaseAuthUser = FirebaseAuth.instance.currentUser;
    final hasSeenOnboarding = prefs.getBool('has_seen_get_started') ?? false;

    final loggedIn = savedAuth && (firebaseAuthUser != null);

    // Initial splash hold for brand presentation
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() {
        _isLoggedIn = loggedIn;
        _hasSeenGetStarted = hasSeenOnboarding;
        _isInitializing = false;
      });
    }
  }

  Future<void> _onLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    ref.invalidate(authUserProvider);
    ref.invalidate(currentUserStreamProvider);
    if (mounted) {
      setState(() {
        _isLoggedIn = false;
        _deniedNoticeShown = false;
      });
    }
  }

  void _onGetStartedCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_get_started', true);
    if (mounted) {
      setState(() {
        _hasSeenGetStarted = true;
      });
    }
  }

  void _denyAndSignOut(BuildContext context) {
    if (_deniedNoticeShown) return;
    _deniedNoticeShown = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', false);
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
      ref.invalidate(authUserProvider);
      ref.invalidate(currentUserStreamProvider);

      if (context.mounted) {
        AppSnackBar.showError(
          context,
          'Access Denied: Please use the Wimalasooriya Admin/Staff App.',
        );
      }

      if (mounted) {
        setState(() {
          _isLoggedIn = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return const SplashScreen();
    }

    if (!_isLoggedIn) {
      if (!_hasSeenGetStarted) {
        return GetStartedScreen(
          onGetStarted: _onGetStartedCompleted,
        );
      }
      return LoginScreen(
        onLoginSuccess: () {
          setState(() {
            _isLoggedIn = true;
            _deniedNoticeShown = false;
          });
        },
      );
    }

    // Role-based customer guard
    final userAsync = ref.watch(currentUserStreamProvider);

    return userAsync.when(
      data: (user) {
        final role = user.role.trim().toLowerCase();
        if (role == 'customer' || role.contains('customer')) {
          return CustomerHomeScreen(
            onLogout: _onLogout,
          );
        }

        // Non-customer role (Admin / Staff) attempting login: deny access and sign out
        _denyAndSignOut(context);
        return LoginScreen(
          onLoginSuccess: () {
            setState(() {
              _isLoggedIn = true;
              _deniedNoticeShown = false;
            });
          },
        );
      },
      loading: () => const SplashScreen(),
      error: (err, stack) {
        // If error fetching user or role, sign out safely
        _denyAndSignOut(context);
        return LoginScreen(
          onLoginSuccess: () {
            setState(() {
              _isLoggedIn = true;
              _deniedNoticeShown = false;
            });
          },
        );
      },
    );
  }
}
