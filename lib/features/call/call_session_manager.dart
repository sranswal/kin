import 'dart:async';
import 'package:flutter/material.dart';

import '../../models/kin_character.dart';
import 'agora_call_service.dart';
import 'kin_call_page.dart';
import 'runtime_api.dart';

enum CallStatus {
  idle,
  connecting,
  active,
  minimized,
  ending,
  ended,
  error,
}

class CallSessionManager extends ChangeNotifier {
  static final CallSessionManager _instance = CallSessionManager._internal();
  static CallSessionManager get instance => _instance;

  CallSessionManager._internal();

  AgoraCallService _callService = AgoraCallService();
  RuntimeApi _runtimeApi = RuntimeApi();

  @visibleForTesting
  set callServiceForTesting(AgoraCallService service) {
    _callService = service;
  }

  @visibleForTesting
  set runtimeApiForTesting(RuntimeApi api) {
    _runtimeApi = api;
  }

  @visibleForTesting
  void setStateForTesting({
    KinCharacter? character,
    CallStatus? status,
    int? seconds,
    bool? characterSpeaking,
  }) {
    if (character != null) _activeCharacter = character;
    if (status != null) _status = status;
    if (seconds != null) _callSeconds = seconds;
    if (characterSpeaking != null) _characterSpeaking = characterSpeaking;
    notifyListeners();
  }

  @visibleForTesting
  void resetForTesting() {
    _stopCallTimer();
    _status = CallStatus.idle;
    _activeCharacter = null;
    _currentSession = null;
    _transcriptBuffer.clear();
    _callSeconds = 0;
    _characterPresent = false;
    _characterSpeaking = false;
    _userSpeaking = false;
    _errorMessage = null;
    notifyListeners();
  }


  AgoraCallService get callService => _callService;
  RuntimeApi get runtimeApi => _runtimeApi;

  KinCharacter? _activeCharacter;
  RuntimeSession? _currentSession;
  CallStatus _status = CallStatus.idle;

  bool _characterPresent = false;
  bool _characterSpeaking = false;
  bool _userSpeaking = false;
  bool _micEnabled = true;
  String? _errorMessage;

  Timer? _callTimer;
  int _callSeconds = 0;

  final List<Map<String, String>> _transcriptBuffer = [];

  KinCharacter? get activeCharacter => _activeCharacter;
  RuntimeSession? get currentSession => _currentSession;
  CallStatus get status => _status;
  bool get isCallActive =>
      _status == CallStatus.connecting ||
      _status == CallStatus.active ||
      _status == CallStatus.minimized;
  bool get isMinimized => _status == CallStatus.minimized;
  bool get isConnected =>
      _status == CallStatus.active || _status == CallStatus.minimized;
  bool get characterPresent => _characterPresent;
  bool get characterSpeaking => _characterSpeaking;
  bool get userSpeaking => _userSpeaking;
  bool get micEnabled => _micEnabled;
  String? get errorMessage => _errorMessage;
  int get callSeconds => _callSeconds;

  String get formattedCallTime {
    final minutes = _callSeconds ~/ 60;
    final seconds = _callSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  int _callGeneration = 0;

  Future<void> startCall(KinCharacter character, {String? appIdOverride}) async {
    if (_status == CallStatus.ending) {
      debugPrint('[CALL_SESSION_MANAGER] startCall ignored: call is currently ending');
      return;
    }

    if (isCallActive) {
      if (_activeCharacter?.id == character.id) {
        if (_status == CallStatus.minimized) {
          _status = CallStatus.active;
          notifyListeners();
        }
        return;
      } else {
        await endCall();
      }
    }

    final int generation = ++_callGeneration;

    _activeCharacter = character;
    _status = CallStatus.connecting;
    _errorMessage = null;
    _callSeconds = 0;
    _characterPresent = false;
    _characterSpeaking = false;
    _userSpeaking = false;
    _micEnabled = true;
    _transcriptBuffer.clear();
    notifyListeners();

    try {
      final session = await _runtimeApi.createSession(characterId: character.id);

      if (generation != _callGeneration ||
          _status == CallStatus.ending ||
          _status == CallStatus.ended ||
          _status == CallStatus.idle) {
        debugPrint('[CALL_SESSION_MANAGER] startCall aborted after createSession');
        try {
          await _runtimeApi.endSession(sessionId: session.sessionId, transcript: []);
        } catch (_) {}
        return;
      }

      _currentSession = session;

      final effectiveAppId = (appIdOverride != null && appIdOverride.isNotEmpty)
          ? appIdOverride
          : session.appId;

      if (effectiveAppId.isEmpty) {
        throw Exception(
          'Agora App ID not configured. Set AGORA_APP_ID in backend or build config.',
        );
      }

      await _callService.join(
        appId: effectiveAppId,
        token: session.rtcToken,
        channel: session.channel,
        uid: session.uid,
        onJoined: () {
          if (generation != _callGeneration ||
              _status == CallStatus.ending ||
              _status == CallStatus.ended ||
              _status == CallStatus.idle) {
            return;
          }
          _status = CallStatus.active;
          _startCallTimer();
          notifyListeners();
        },
        onRemoteUserJoined: (remoteUid) {
          if (generation != _callGeneration ||
              _status == CallStatus.ending ||
              _status == CallStatus.ended ||
              _status == CallStatus.idle) {
            return;
          }
          _characterPresent = true;
          notifyListeners();
        },
        onRemoteUserLeft: (remoteUid) {
          if (generation != _callGeneration ||
              _status == CallStatus.ending ||
              _status == CallStatus.ended ||
              _status == CallStatus.idle) {
            return;
          }
          _characterPresent = false;
          notifyListeners();
        },
        onAudioVolume: ({required int uid, required int volume}) {
          if (generation != _callGeneration ||
              _status == CallStatus.ending ||
              _status == CallStatus.ended ||
              _status == CallStatus.idle) {
            return;
          }
          if (uid == 0 || uid == session.uid) {
            final isSpeaking = volume > 8;
            if (_userSpeaking != isSpeaking) {
              _userSpeaking = isSpeaking;
              notifyListeners();
            }
          } else {
            final isSpeaking = volume > 8;
            if (_characterSpeaking != isSpeaking) {
              _characterSpeaking = isSpeaking;
              notifyListeners();
            }
          }
        },
        onTranscriptTurn: (role, text) {
          if (generation != _callGeneration ||
              _status == CallStatus.ending ||
              _status == CallStatus.ended ||
              _status == CallStatus.idle) {
            return;
          }
          recordTranscriptTurn(role, text);
        },
        onError: (message) {
          if (generation != _callGeneration ||
              _status == CallStatus.ending ||
              _status == CallStatus.ended ||
              _status == CallStatus.idle) {
            return;
          }
          _errorMessage = message;
          _status = CallStatus.error;
          notifyListeners();
        },
      );
    } catch (e) {
      if (generation != _callGeneration ||
          _status == CallStatus.ending ||
          _status == CallStatus.ended ||
          _status == CallStatus.idle) {
        return;
      }
      _errorMessage = e.toString();
      _status = CallStatus.error;
      notifyListeners();
      rethrow;
    }
  }

  void recordTranscriptTurn(String role, String text) {
    if (text.trim().isNotEmpty) {
      _transcriptBuffer.add({'role': role, 'text': text.trim()});
    }
  }

  void minimize() {
    if (isCallActive) {
      _status = CallStatus.minimized;
      notifyListeners();
    }
  }

  void restore(BuildContext context) {
    if (!isCallActive || _activeCharacter == null) return;
    _status = CallStatus.active;
    notifyListeners();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => KinCallPage(
          character: _activeCharacter!,
        ),
      ),
    );
  }

  Future<void> toggleMic() async {
    final next = !_micEnabled;
    await _callService.setMicEnabled(next);
    _micEnabled = next;
    notifyListeners();
  }

  Future<void> toggleSpeaker() async {
    await _callService.setSpeakerphoneEnabled(true);
  }

  Future<void> endCall() async {
    if (_status == CallStatus.idle ||
        _status == CallStatus.ending ||
        _status == CallStatus.ended) {
      debugPrint('[CALL_SESSION_MANAGER] endCall() ignored: current status is $_status');
      return;
    }

    _callGeneration++;
    _status = CallStatus.ending;
    _stopCallTimer();
    notifyListeners();

    final session = _currentSession;
    final turns = List<Map<String, String>>.from(_transcriptBuffer);

    try {
      await _callService.leave();
    } catch (e) {
      debugPrint('[CALL_SESSION_MANAGER] error leaving agora: $e');
    }

    if (session != null) {
      try {
        await _runtimeApi.endSession(
          sessionId: session.sessionId,
          transcript: turns,
        );
      } catch (e) {
        debugPrint('[CALL_SESSION_MANAGER] error ending session on backend: $e');
      }
    }

    _status = CallStatus.ended;
    notifyListeners();

    _status = CallStatus.idle;
    _activeCharacter = null;
    _currentSession = null;
    _transcriptBuffer.clear();
    _callSeconds = 0;
    _characterPresent = false;
    _characterSpeaking = false;
    _userSpeaking = false;
    notifyListeners();
  }

  void _startCallTimer() {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _callSeconds++;
      notifyListeners();
    });
  }

  void _stopCallTimer() {
    _callTimer?.cancel();
    _callTimer = null;
  }
}
