import 'dart:convert';

import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';

class RuntimeSession {
  final String agentId;
  final String characterId;
  final String characterName;
  final String channel;
  final int uid;
  final String rtcToken;
  final String appId;

  const RuntimeSession({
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

  Future<RuntimeSession> createSession({required String characterId}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/runtime/session'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'character_id': characterId}),
    );

    if (response.statusCode != 200) {
      throw Exception('Runtime session failed: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    return RuntimeSession.fromJson(json);
  }
}
