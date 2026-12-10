/// Environment variables config (--dart-define-from-file=.env.json se override hoti hai)
class AppConfig {
  /// Strong Admin Password (default: Dg#9xK!2026$mP)
  static const String adminPassword = String.fromEnvironment(
    'ADMIN_PASSWORD',
    defaultValue: r'Dg#9xK!2026$mP',
  );

  /// Har mahine ki kis tareekh ko installment check ho (1-28)
  static const int checkDay = int.fromEnvironment(
    'CHECK_DAY',
    defaultValue: 1,
  );

  /// Backend Base URL
  static const String backendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: '',
  );

  /// Strong password check: kam az kam 8 chars, upper, lower, digit, special char
  static bool isStrongPassword(String password) {
    if (password.length < 8) return false;
    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasLower = RegExp(r'[a-z]').hasMatch(password);
    final hasDigit = RegExp(r'[0-9]').hasMatch(password);
    final hasSpecial = RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(password);
    return hasUpper && hasLower && hasDigit && hasSpecial;
  }
}
