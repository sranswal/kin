import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Service responsible for realistic call lifecycle audio cues.
///
/// Lifecycle sound rules:
/// - [playConnecting]: Plays looping ringing/connection tone while establishing the call.
/// - [stopConnecting]: Stops the connection tone immediately when call becomes active.
/// - [playCallEnded]: Plays a single short disconnect chime when call ends.
/// - [stopAll]: Halts all audio immediately.
class CallSoundService {
  final AudioPlayer? _player;
  final bool _disabled;
  bool _isPlayingConnecting = false;

  CallSoundService({AudioPlayer? player, bool? disabled})
      : _disabled = disabled ?? (player == null && _isRunningInTest()),
        _player = (disabled == true || (player == null && _isRunningInTest()))
            ? null
            : (player ?? AudioPlayer());

  factory CallSoundService.noop() => CallSoundService(disabled: true);

  static bool _isRunningInTest() {
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  /// Starts the looping connecting/ringing tone.
  Future<void> playConnecting() async {
    if (_disabled || _player == null) return;
    try {
      if (_isPlayingConnecting) return;
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('sounds/call_connecting.wav'));
      _isPlayingConnecting = true;
      debugPrint('[SOUND] playing connecting ringtone');
    } catch (e) {
      debugPrint('[SOUND] playConnecting error (handled): $e');
    }
  }

  /// Immediately stops the connecting tone.
  Future<void> stopConnecting() async {
    if (_disabled || _player == null) return;
    try {
      if (_isPlayingConnecting) {
        _isPlayingConnecting = false;
        await _player.stop();
        debugPrint('[SOUND] stopped connecting ringtone');
      }
    } catch (e) {
      debugPrint('[SOUND] stopConnecting error (handled): $e');
    }
  }

  /// Plays the short call-ended disconnect chime once.
  Future<void> playCallEnded() async {
    if (_disabled || _player == null) return;
    try {
      _isPlayingConnecting = false;
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.release);
      await _player.play(AssetSource('sounds/call_ended.wav'));
      debugPrint('[SOUND] playing call ended chime');
    } catch (e) {
      debugPrint('[SOUND] playCallEnded error (handled): $e');
    }
  }

  /// Stops all active audio.
  Future<void> stopAll() async {
    if (_disabled || _player == null) return;
    try {
      _isPlayingConnecting = false;
      await _player.stop();
    } catch (e) {
      debugPrint('[SOUND] stopAll error (handled): $e');
    }
  }

  /// Disposes underlying player resources.
  void dispose() {
    if (_disabled || _player == null) return;
    try {
      _isPlayingConnecting = false;
      _player.dispose();
    } catch (e) {
      debugPrint('[SOUND] dispose error (handled): $e');
    }
  }
}
