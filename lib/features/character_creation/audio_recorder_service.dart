import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../call/agora_call_service.dart';

class AudioRecorderService {
  final AudioRecorder _recorder = AudioRecorder();
  String? _currentFilePath;

  Future<bool> hasPermission() async {
    return AgoraCallService.requestMicrophonePermission();
  }

  Future<String?> start() async {
    final granted = await hasPermission();
    if (!granted) {
      debugPrint('Microphone permission not granted.');
      return null;
    }

    try {
      final Directory tempDir = await getTemporaryDirectory();
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String filePath = '${tempDir.path}/kin_speech_$timestamp.m4a';

      const config = RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 44100,
        bitRate: 128000,
      );

      await _recorder.start(config, path: filePath);
      _currentFilePath = filePath;
      debugPrint('Audio recording started at: $filePath');
      return filePath;
    } catch (e) {
      debugPrint('Error starting audio recording: $e');
      return null;
    }
  }

  Future<String?> stop() async {
    try {
      final String? path = await _recorder.stop();
      debugPrint('Audio recording stopped: $path');
      final result = path ?? _currentFilePath;
      _currentFilePath = null;
      return result;
    } catch (e) {
      debugPrint('Error stopping audio recording: $e');
      _currentFilePath = null;
      return null;
    }
  }

  Future<void> cancel() async {
    try {
      if (await _recorder.isRecording()) {
        await _recorder.stop();
      }
    } catch (e) {
      debugPrint('Error canceling audio recorder: $e');
    } finally {
      _currentFilePath = null;
    }
  }

  Future<bool> isRecording() async {
    return _recorder.isRecording();
  }

  void dispose() {
    _recorder.dispose();
  }
}
