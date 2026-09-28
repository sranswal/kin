import 'dart:convert';

import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';

class RuntimeSession {
  final String sessionId;
  final String agentId;
  final String characterId;
  final String characterName;
  final String channel;
  final int uid;
  final String rtcToken;
  final String appId;

  const RuntimeSession({
    required this.sessionId,
    required this.agentId,
    required this.characterId,
    required this.characterName,
    required this.channel,
    required this.uid,
    required this.rtcToken,
    required this.appId,
  });

  factory RuntimeSession.fromJson(Map<String, dynamic> json) {
    final appIdFromBackend = json['app_id'] as String? ?? '';
    final resolvedAppId = appIdFromBackend.isNotEmpty
        ? appIdFromBackend
        : AppConfig.agoraAppIdOverride;

    return RuntimeSession(
      sessionId: json['session_id'] as String? ?? json['channel'] as String? ?? '',
      agentId: json['agent_id'] as String,
      characterId: json['character_id'] as String,
      characterName: json['character_name'] as String,
      channel: json['channel'] as String,
      uid: json['uid'] as int,
      rtcToken: json['rtc_token'] as String,
      appId: resolvedAppId,
    );
  }
}

class RuntimeApi {
  String get baseUrl => AppConfig.backendUrl;

  Future<RuntimeSession> createSession({
    required String characterId,
    String userId = 'default_user',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/runtime/session'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'character_id': characterId,
        'user_id': userId,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Runtime session failed: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    return RuntimeSession.fromJson(json);
  }

  Future<Map<String, dynamic>> endSession({
    required String sessionId,
    List<Map<String, String>> transcript = const [],
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/runtime/session/$sessionId/end'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'transcript': transcript,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('End session failed: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}

