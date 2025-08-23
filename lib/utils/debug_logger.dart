import 'package:flutter/foundation.dart';

/// Debug logger utility for the WACCI app
/// Provides colorful, categorized logging for easier debugging
class DebugLogger {
  static const bool _isDebugMode = kDebugMode;
  
  // Emoji prefixes for different log types
  static const String _auth = '🔐';
  static const String _cart = '🛒';
  static const String _order = '📦';
  static const String _product = '🛍️';
  static const String _firebase = '🔥';
  static const String _ui = '🎨';
  static const String _api = '🌐';
  static const String _error = '❌';
  static const String _success = '✅';
  static const String _warning = '⚠️';
  static const String _info = 'ℹ️';

  /// Log authentication related messages
  static void auth(String message, [String? context]) {
    _log('$_auth [AUTH${context != null ? '_$context' : ''}] $message');
  }

  /// Log cart related messages
  static void cart(String message, [String? context]) {
    _log('$_cart [CART${context != null ? '_$context' : ''}] $message');
  }

  /// Log order related messages
  static void order(String message, [String? context]) {
    _log('$_order [ORDER${context != null ? '_$context' : ''}] $message');
  }

  /// Log product related messages
  static void product(String message, [String? context]) {
    _log('$_product [PRODUCT${context != null ? '_$context' : ''}] $message');
  }

  /// Log Firebase related messages
  static void firebase(String message, [String? context]) {
    _log('$_firebase [FIREBASE${context != null ? '_$context' : ''}] $message');
  }

  /// Log UI related messages
  static void ui(String message, [String? context]) {
    _log('$_ui [UI${context != null ? '_$context' : ''}] $message');
  }

  /// Log API related messages
  static void api(String message, [String? context]) {
    _log('$_api [API${context != null ? '_$context' : ''}] $message');
  }

  /// Log error messages
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _log('$_error [ERROR] $message${error != null ? ' - Error: $error' : ''}');
    if (stackTrace != null && _isDebugMode) {
      _log('Stack trace: $stackTrace');
    }
  }

  /// Log success messages
  static void success(String message, [String? context]) {
    _log('$_success [SUCCESS${context != null ? '_$context' : ''}] $message');
  }

  /// Log warning messages
  static void warning(String message, [String? context]) {
    _log('$_warning [WARNING${context != null ? '_$context' : ''}] $message');
  }

  /// Log info messages
  static void info(String message, [String? context]) {
    _log('$_info [INFO${context != null ? '_$context' : ''}] $message');
  }

  /// Log performance timing
  static void timing(String operation, Duration duration, [String? context]) {
    _log('⏱️ [TIMING${context != null ? '_$context' : ''}] $operation took ${duration.inMilliseconds}ms');
  }

  /// Log network requests
  static void network(String method, String url, {int? statusCode, Duration? duration}) {
    final durationText = duration != null ? ' (${duration.inMilliseconds}ms)' : '';
    final statusText = statusCode != null ? ' - Status: $statusCode' : '';
    _log('🌐 [NETWORK] $method $url$statusText$durationText');
  }

  /// Log user actions
  static void userAction(String action, [Map<String, dynamic>? data]) {
    final dataText = data != null ? ' - Data: $data' : '';
    _log('👤 [USER_ACTION] $action$dataText');
  }

  /// Log navigation events
  static void navigation(String from, String to, [Map<String, dynamic>? arguments]) {
    final argsText = arguments != null ? ' with args: $arguments' : '';
    _log('🚀 [NAVIGATION] $from → $to$argsText');
  }

  /// Private method to handle actual logging
  static void _log(String message) {
    if (_isDebugMode) {
      print(message);
    }
  }

  /// Start a timer for performance measurement
  static Stopwatch startTimer() {
    return Stopwatch()..start();
  }

  /// Stop timer and log the result
  static void stopTimer(Stopwatch stopwatch, String operation, [String? context]) {
    stopwatch.stop();
    timing(operation, stopwatch.elapsed, context);
  }

  /// Log object/data with pretty formatting
  static void data(String label, dynamic data, [String? context]) {
    _log('📊 [DATA${context != null ? '_$context' : ''}] $label: $data');
  }

  /// Log state changes
  static void stateChange(String widget, String from, String to, [Map<String, dynamic>? data]) {
    final dataText = data != null ? ' - Data: $data' : '';
    _log('🔄 [STATE_CHANGE] $widget: $from → $to$dataText');
  }

  /// Log custom messages with custom emoji
  static void custom(String emoji, String category, String message) {
    _log('$emoji [$category] $message');
  }
}

/// Extension to add debug logging to any object
extension DebugLoggingExtension on Object {
  /// Quick debug log for any object
  void debugLog([String? label]) {
    DebugLogger.data(label ?? runtimeType.toString(), toString());
  }
}
