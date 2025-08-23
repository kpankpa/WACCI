/// Debug configuration for the WACCI app
/// Controls which debug features are enabled
class DebugConfig {
  // Master debug switch - turn off in production
  static const bool isDebugMode = true;
  
  // Feature-specific debug switches
  static const bool enableAuthDebug = true;
  static const bool enableCartDebug = true;
  static const bool enableOrderDebug = true;
  static const bool enableProductDebug = true;
  static const bool enableFirebaseDebug = true;
  static const bool enableUIDebug = true;
  static const bool enableNavigationDebug = true;
  static const bool enableNetworkDebug = true;
  static const bool enablePerformanceDebug = true;
  
  // Debug levels
  static const bool enableVerboseLogging = true;
  static const bool enableTimingLogs = true;
  static const bool enableStackTraces = true;
  
  // Debug visual indicators
  static const bool showDebugBanner = false;
  static const bool showPerformanceOverlay = false;
  static const bool showSemanticsDebugger = false;
  
  // Mock data settings
  static const bool useMockData = false;
  static const bool simulateNetworkDelay = false;
  static const int networkDelayMs = 1000;
  
  // Error simulation
  static const bool simulateErrors = false;
  static const double errorRate = 0.1; // 10% chance of simulated error
  
  // Database debug settings
  static const bool logFirestoreOperations = true;
  static const bool logAuthOperations = true;
  static const bool logStorageOperations = true;
  
  // UI debug settings
  static const bool logWidgetBuilds = false; // Can be very verbose
  static const bool logStatChanges = true;
  static const bool logUserInteractions = true;
  
  // Performance monitoring
  static const bool monitorMemoryUsage = false;
  static const bool monitorFrameRate = false;
  
  // Remote debugging
  static const bool enableRemoteDebugging = false;
  static const String remoteDebugEndpoint = 'https://your-debug-server.com/logs';
}

/// Debug utilities and helpers
class DebugUtils {
  /// Format object for debug output
  static String formatObject(Object? obj, {int maxLength = 200}) {
    if (obj == null) return 'null';
    
    String str = obj.toString();
    if (str.length > maxLength) {
      str = '${str.substring(0, maxLength)}...';
    }
    return str;
  }
  
  /// Create a debug boundary for grouping related logs
  static void startDebugSection(String title) {
    if (DebugConfig.isDebugMode) {
      print('\n${'=' * 50}');
      print('🔍 DEBUG SECTION: $title');
      print('=' * 50);
    }
  }
  
  /// End a debug boundary
  static void endDebugSection(String title) {
    if (DebugConfig.isDebugMode) {
      print('🏁 END SECTION: $title');
      print('${'=' * 50}\n');
    }
  }
  
  /// Log a divider for organization
  static void logDivider([String? label]) {
    if (DebugConfig.isDebugMode) {
      final divider = '-' * 30;
      print(label != null ? '$divider $label $divider' : divider);
    }
  }
  
  /// Generate a unique session ID for tracking
  static String generateSessionId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
  
  /// Check if specific debug feature is enabled
  static bool isFeatureEnabled(String feature) {
    switch (feature.toLowerCase()) {
      case 'auth':
        return DebugConfig.enableAuthDebug;
      case 'cart':
        return DebugConfig.enableCartDebug;
      case 'order':
        return DebugConfig.enableOrderDebug;
      case 'product':
        return DebugConfig.enableProductDebug;
      case 'firebase':
        return DebugConfig.enableFirebaseDebug;
      case 'ui':
        return DebugConfig.enableUIDebug;
      case 'navigation':
        return DebugConfig.enableNavigationDebug;
      case 'network':
        return DebugConfig.enableNetworkDebug;
      case 'performance':
        return DebugConfig.enablePerformanceDebug;
      default:
        return DebugConfig.isDebugMode;
    }
  }
}
