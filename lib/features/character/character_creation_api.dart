import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../core/config/app_config.dart';
import '../../models/kin_character.dart';

class CharacterCreationApi {
  String get baseUrl => AppConfig.backendUrl;

  /// Resolves the appropriate audio MediaType based on file extension.
  static MediaType resolveMediaType(String filePath) {
    final ext = filePath.split('.').last.toLowerCase();
    switch (ext) {
      case 'm4a':
        return MediaType('audio', 'm4a');
      case 'mp4':
        return MediaType('audio', 'mp4');
      case 'wav':
        return MediaType('audio', 'wav');
      case 'aac':
        return MediaType('audio', 'aac');
      case 'webm':
        return MediaType('audio', 'webm');
      case 'mp3':
        return MediaType('audio', 'mpeg');
      case 'ogg':
      case 'oga':
        return MediaType('audio', 'ogg');
      case 'flac':
        return MediaType('audio', 'flac');
      default:
        return MediaType('audio', 'm4a');
    }
  }

  /// Transcribes a recorded audio file by uploading it to the backend speech endpoint.
  Future<String> transcribeAudio(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Audio file does not exist at $filePath');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/speech/transcribe'),
    );

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        filePath,
        contentType: resolveMediaType(filePath),
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw Exception('Speech transcription failed: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['transcript'] as String? ?? '').trim();
  }

  /// Sends a natural language description to CreatorAgent and returns a structured KinCharacter.
  Future<KinCharacter> extractCharacter(String description) async {
    final response = await http.post(
      Uri.parse('$baseUrl/characters/extract'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'description': description}),
    );

    if (response.statusCode != 200) {
      throw Exception('Character extraction failed: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return KinCharacter.fromJson(json);
  }
}
