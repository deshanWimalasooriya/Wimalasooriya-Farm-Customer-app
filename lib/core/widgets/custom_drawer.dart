// Export AppDrawer as the canonical customer drawer
export 'app_drawer.dart';

import 'package:flutter/material.dart';
import 'app_drawer.dart';

/// Backward-compatible alias for AppDrawer
class CustomNavigationDrawer extends StatelessWidget {
  final VoidCallback? onLogout;

  const CustomNavigationDrawer({
    super.key,
    this.onLogout,
    VoidCallback? onOpenTeamLabor,
    VoidCallback? onOpenShops,
    VoidCallback? onOpenBulkOrders,
    VoidCallback? onOpenFleet,
  });

  @override
  Widget build(BuildContext context) {
    return AppDrawer(onLogout: onLogout);
  }
}
