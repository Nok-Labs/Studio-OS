import 'package:flutter/foundation.dart';

class ApiConstants {
  const ApiConstants._();

  // Local backend. Android emulators reach the host at 10.0.2.2.
  static const String _localBaseUrl = 'http://localhost:8080';

  // Hosted backend.
  static const String _remoteBaseUrl =
      'https://niyiayooluwa-hololine.hf.space/studio/';

  /// Debug builds use the local server; release builds use the hosted server.
  static const String baseUrl = kDebugMode ? _localBaseUrl : _remoteBaseUrl;

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 12);
}

class UIConstants {
  const UIConstants._();

  // Spacing scale (dp).
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  // Below this width the rail becomes a drawer.
  static const double shellBreakpoint = 700;

  // Height of one row in the rail.
  static const double railControlHeight = 36;

  // Icon sizes (dp).
  static const double iconSm = 16;
  static const double iconMd = 18;
}
