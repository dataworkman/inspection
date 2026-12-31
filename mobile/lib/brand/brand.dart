import 'package:flutter/foundation.dart';

/// Which brand this build is for, chosen at build time:
///   flutter run --dart-define=BRAND=bbqrice
/// Without it the app keeps its original, neutral look.
const String kBrandId = String.fromEnvironment('BRAND');

/// True for the BBQ+Rice Korean BBQ Bowl build.
const bool kIsBbqRice = kBrandId == 'bbqrice';

/// Names and demo accounts that change with the brand. Colors live in
/// AppColors (theme/app_theme.dart) so they stay compile-time constants.
abstract final class Brand {
  static const appTitle =
      kIsBbqRice ? 'BBQ+Rice Inspection' : 'Store Inspection';

  /// Shown under the logo on the login screen.
  static const tagline =
      kIsBbqRice ? 'Korean BBQ Bowl · Store Inspection' : 'Sign in to continue';

  /// Demo inspector prefilled in debug builds (see README).
  static String get demoEmail => kDebugMode
      ? (kIsBbqRice ? 'inspector@bbq.test' : 'inspector@bakery-inspection.test')
      : '';

  /// Demo password prefilled in debug builds (see README).
  static const demoPassword = kIsBbqRice ? '1234' : 'password123';
}
