import 'package:flutter/foundation.dart';

class DatabaseSeeder {
  /// Disabled in the Customer App: seeding or writing `farm_metrics` and
  /// admin operational collections belongs strictly to the Admin App.
  static Future<void> seedIfEmpty() async {
    debugPrint('DatabaseSeeder.seedIfEmpty skipped in Customer App.');
  }
}

