import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';
import '../../models/kin_character.dart';

class CharacterApi {
  final http.Client _client;

  CharacterApi({http.Client? client}) : _client = client ?? http.Client();

  String get baseUrl => AppConfig.backendUrl;

  Future<List<KinCharacter>> listCharacters() async {
    final response = await _client.get(
      Uri.parse('$baseUrl/characters'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to list characters: ${response.body}');
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((item) => KinCharacter.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<KinCharacter> getCharacter(String characterId) async {
    final response = await _client.get(
      Uri.parse('$baseUrl/characters/$characterId'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to get character $characterId: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return KinCharacter.fromJson(json);
  }

  Future<KinCharacter> saveCharacter(KinCharacter character) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/characters'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(character.toJson()),
    );

    if (response.statusCode == 201) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return KinCharacter.fromJson(json);
    } else if (response.statusCode == 409) {
      // If already exists, update
      final updateResponse = await _client.put(
        Uri.parse('$baseUrl/characters/${character.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(character.toJson()),
      );
      if (updateResponse.statusCode == 200) {
        final json = jsonDecode(updateResponse.body) as Map<String, dynamic>;
        return KinCharacter.fromJson(json);
      }
      throw Exception('Failed to update character: ${updateResponse.body}');
    } else {
      throw Exception('Failed to save character: ${response.body}');
    }
  }

  Future<bool> deleteCharacter(String characterId) async {
    final response = await _client.delete(
      Uri.parse('$baseUrl/characters/$characterId'),
    );
    if (response.statusCode != 200) {
      final msg = response.body.isNotEmpty ? response.body : 'Status ${response.statusCode}';
      throw Exception('Failed to delete character: $msg');
    }
    return true;
  }

  Future<List<KinCharacter>> listBin() async {
    final response = await _client.get(
      Uri.parse('$baseUrl/characters/bin'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to list bin: ${response.body}');
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((item) => KinCharacter.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<KinCharacter> restoreCharacter(String characterId) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/characters/$characterId/restore'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to restore character $characterId: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return KinCharacter.fromJson(json);
  }

  Future<bool> permanentlyDeleteCharacter(String characterId) async {
    final response = await _client.delete(
      Uri.parse('$baseUrl/characters/$characterId/permanent'),
    );
    return response.statusCode == 200;
  }

  Future<int> emptyBin() async {
    final response = await _client.delete(
      Uri.parse('$baseUrl/characters/bin'),
    );
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return (json['deleted_count'] as num?)?.toInt() ?? 0;
    }
    return 0;
  }

  Future<Map<String, dynamic>?> getRelationship(
    String characterId, {
    String userId = 'default_user',
  }) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/characters/$characterId/relationship?user_id=$userId'),
        headers: {'Accept': 'application/json'},
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getMemories(
    String characterId, {
    String userId = 'default_user',
    int limit = 20,
  }) async {
    try {
      final response = await _client.get(
        Uri.parse(
          '$baseUrl/characters/$characterId/memories?user_id=$userId&limit=$limit',
        ),
        headers: {'Accept': 'application/json'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final list = data['memories'] as List<dynamic>? ?? [];
        return list
            .map((item) => item as Map<String, dynamic>)
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
