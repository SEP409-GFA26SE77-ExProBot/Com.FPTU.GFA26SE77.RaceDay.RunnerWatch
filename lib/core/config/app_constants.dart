class AppConstants {
  const AppConstants._();

  static const holdDuration = Duration(seconds: 3);
  static const countdownDuration = Duration(seconds: 5);
  static const locationInterval = Duration(seconds: 12);
  static const authCodeLifetime = Duration(minutes: 5);
  static const requestTimeout = Duration(seconds: 10);
  static const maxRetryDelay = Duration(seconds: 30);
}
