import 'package:flutter/foundation.dart';

/// Centralized runtime application configuration.
///
/// Supports runtime overrides via `--dart-define`:
/// - `KIN_BACKEND_URL`: Custom backend URL.
/// - `AGORA_APP_ID`: Optional client-side Agora App ID override.
class AppConfig {
  AppConfig._();

  static const String _envBackendUrl = String.fromEnvironment(
    'KIN_BACKEND_URL',
  );

  static const String _envAgoraAppId = String.fromEnvironment(
    'AGORA_APP_ID',
  );

  /// Resolves the backend base URL dynamically based on environment and platform.
  static String get backendUrl {
    if (_envBackendUrl.isNotEmpty) {
      return _envBackendUrl;
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // Default Android emulator loopback alias
      return 'http://10.0.2.2:8000';
    }

    return 'http://localhost:8000';
  }

  /// Optional override for Agora App ID.
  /// When empty, the client relies on the `app_id` returned dynamically
  /// by the backend `/runtime/session` response.
  static String get agoraAppIdOverride => _envAgoraAppId;
}
