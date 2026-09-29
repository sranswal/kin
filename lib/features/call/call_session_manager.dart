import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/services/permission_service.dart';
import '../../models/kin_character.dart';
import 'agora_call_service.dart';
import 'call_sound_service.dart';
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

enum ConversationState {
  idle,
  listening,
  thinking,
  speaking,
}

class CallSessionManager extends ChangeNotifier {
  static final CallSessionManager _instance = CallSessionManager._internal();
  static CallSessionManager get instance => _instance;

  CallSessionManager._internal();

  AgoraCallService _callService = AgoraCallService();
  RuntimeApi _runtimeApi = RuntimeApi();
  CallSoundService _soundService = CallSoundService();

  @visibleForTesting
  set callServiceForTesting(AgoraCallService service) {
    _callService = service;
  }

  @visibleForTesting
  set runtimeApiForTesting(RuntimeApi api) {
    _runtimeApi = api;
  }

  @visibleForTesting
  set soundServiceForTesting(CallSoundService service) {
    _soundService = service;
  }

  @visibleForTesting
  void setStateForTesting({
    KinCharacter? character,
    CallStatus? status,
    int? seconds,
    bool? characterSpeaking,
    bool? characterPresent,
    ConversationState? conversationState,
    String? currentEmotion,
    double? emotionIntensity,
    double? remoteAudioLevel,
  }) {
    if (character != null) _activeCharacter = character;
    if (status != null) _status = status;
    if (seconds != null) _callSeconds = seconds;
    if (characterSpeaking != null) _characterSpeaking = characterSpeaking;
    if (characterPresent != null) _characterPresent = characterPresent;
    if (conversationState != null) _conversationState = conversationState;
    if (currentEmotion != null) _currentEmotion = currentEmotion;
    if (emotionIntensity != null) _emotionIntensity = emotionIntensity;
    if (remoteAudioLevel != null) _remoteAudioLevel = remoteAudioLevel;
    notifyListeners();
  }

  @visibleForTesting
  void setStatusForTesting(CallStatus status, {String? reason}) {
    _setStatus(status, reason: reason);
  }

  @visibleForTesting
  void setEmotionForTesting({required String emotion, required double intensity}) {
    _currentEmotion = emotion;
    _emotionIntensity = intensity;
    notifyListeners();
  }

  @visibleForTesting
  void setConversationStateForTesting(ConversationState state) {
    _setConversationState(state);
  }

  @visibleForTesting
  void resetForTesting() {
    _stopCallTimer();
    _soundService.stopAll();
    _soundService = CallSoundService();
    _status = CallStatus.idle;
    _conversationState = ConversationState.idle;
    _currentEmotion = 'neutral';
    _emotionIntensity = 0.35;
    _remoteAudioLevel = 0.0;
    _activeCharacter = null;
    _currentSession = null;
    _transcriptBuffer.clear();
    _callSeconds = 0;
    _characterPresent = false;
    _characterSpeaking = false;
    _userSpeaking = false;
    _errorMessage = null;
    _hasPlayedConnectedSound = false;
    notifyListeners();
  }

  AgoraCallService get callService => _callService;
  RuntimeApi get runtimeApi => _runtimeApi;
  CallSoundService get soundService => _soundService;

  KinCharacter? _activeCharacter;
  RuntimeSession? _currentSession;
  CallStatus _status = CallStatus.idle;
  ConversationState _conversationState = ConversationState.idle;
  String _currentEmotion = 'neutral';
  double _emotionIntensity = 0.35;
  double _remoteAudioLevel = 0.0;

  bool _characterPresent = false;
  bool _characterSpeaking = false;
  bool _userSpeaking = false;
  bool _micEnabled = true;
  String? _errorMessage;

  Timer? _callTimer;
  int _callSeconds = 0;

  bool _hasPlayedConnectedSound = false;
  bool get hasPlayedConnectedSound => _hasPlayedConnectedSound;

  final List<Map<String, String>> _transcriptBuffer = [];

  KinCharacter? get activeCharacter => _activeCharacter;
  RuntimeSession? get currentSession => _currentSession;
  CallStatus get status => _status;
  ConversationState get conversationState => _conversationState;
  String get currentEmotion => _currentEmotion;
  double get emotionIntensity => _emotionIntensity;
  double get remoteAudioLevel => _remoteAudioLevel;

  void _setConversationState(ConversationState newState) {
    if (_conversationState == newState) return;
    _conversationState = newState;
    debugPrint('[CONVERSATION] state=${newState.name}');
    notifyListeners();
  }

  bool get isCallActive =>
      _status == CallStatus.connecting ||
      _status == CallStatus.active ||
      _status == CallStatus.minimized;
  bool get hasActiveCall => isCallActive;
  String? get activeCharacterId => _activeCharacter?.id;
  String? get activeCharacterName => _activeCharacter?.name;
  bool get isMinimized => _status == CallStatus.minimized;
  bool get isConnected =>
      _status == CallStatus.active || _status == CallStatus.minimized;

  bool isCharacterOnCall(String characterId) {
    return hasActiveCall && activeCharacterId == characterId;
  }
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

  void _setStatus(CallStatus newStatus, {String? reason}) {
    if (_status == newStatus) return;

    // Hard guard against illegal transitions during or after teardown:
    if (_status == CallStatus.ending &&
        (newStatus == CallStatus.connecting ||
            newStatus == CallStatus.active ||
            newStatus == CallStatus.minimized)) {
      debugPrint(
        '[CALL] Rejected illegal status transition $_status -> $newStatus${reason != null ? " ($reason)" : ""}',
      );
      return;
    }

    if (_status == CallStatus.ended &&
        (newStatus == CallStatus.connecting ||
            newStatus == CallStatus.active ||
            newStatus == CallStatus.minimized ||
            newStatus == CallStatus.ending)) {
      debugPrint(
        '[CALL] Rejected illegal status transition $_status -> $newStatus${reason != null ? " ($reason)" : ""}',
      );
      return;
    }

    _status = newStatus;
    debugPrint('[CALL] status -> ${newStatus.name}');

    // Audio cue transitions
    switch (newStatus) {
      case CallStatus.connecting:
        _soundService.playConnecting();
        break;
      case CallStatus.active:
        _soundService.stopConnecting();
        if (!_hasPlayedConnectedSound) {
          _hasPlayedConnectedSound = true;
          _soundService.playConnected();
        }
        break;
      case CallStatus.ending:
        _soundService.stopConnecting();
        _soundService.playCallEnded();
        break;
      case CallStatus.ended:
      case CallStatus.idle:
        _soundService.stopConnecting();
        break;
      case CallStatus.error:
        _soundService.stopAll();
        break;
      case CallStatus.minimized:
        break;
    }

    notifyListeners();
  }

  Future<void> startCall(KinCharacter character, {String? appIdOverride}) async {
    debugPrint('[CALL] start requested');
    if (_status == CallStatus.ending || _status == CallStatus.ended) {
      debugPrint('[CALL] startCall rejected: status is $_status');
      return;
    }

    if (isCallActive) {
      if (_activeCharacter?.id == character.id) {
        if (_status == CallStatus.minimized) {
          _setStatus(CallStatus.active, reason: 'un-minimized');
        }
        return;
      } else {
        await endCall();
      }
    }

    final int generation = ++_callGeneration;

    _activeCharacter = character;
    _errorMessage = null;
    _callSeconds = 0;
    _characterPresent = false;
    _characterSpeaking = false;
    _userSpeaking = false;
    _micEnabled = true;
    _hasPlayedConnectedSound = false;
    _transcriptBuffer.clear();

    _setStatus(CallStatus.connecting);

    try {
      final session = await _runtimeApi.createSession(characterId: character.id);

      if (generation != _callGeneration ||
          _status == CallStatus.ending ||
          _status == CallStatus.ended ||
          _status == CallStatus.idle) {
        debugPrint('[CALL] startCall aborted after createSession');
        try {
          unawaited(_runtimeApi.endSession(sessionId: session.sessionId, transcript: []));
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
          debugPrint('[CALL] Agora connection established');
          if (_characterPresent) {
            _startCallTimer();
            _setStatus(CallStatus.active, reason: 'channel joined and character already present');
          }
        },
        onRemoteUserJoined: (remoteUid) {
          if (generation != _callGeneration ||
              _status == CallStatus.ending ||
              _status == CallStatus.ended ||
              _status == CallStatus.idle) {
            return;
          }
          debugPrint('[CALL] agent/user joined: remoteUid=$remoteUid');
          _characterPresent = true;
          _startCallTimer();
          _setStatus(CallStatus.active, reason: 'agent joined');
        },
        onRemoteUserLeft: (remoteUid) {
          if (generation != _callGeneration ||
              _status == CallStatus.ending ||
              _status == CallStatus.ended ||
              _status == CallStatus.idle) {
            return;
          }
          debugPrint('[CALL] agent/user left: remoteUid=$remoteUid');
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
              if (isSpeaking) {
                _setConversationState(ConversationState.listening);
              } else if (!_characterSpeaking) {
                _setConversationState(ConversationState.thinking);
              }
              notifyListeners();
            }
          } else {
            if (!_characterPresent || _status == CallStatus.connecting) {
              debugPrint('[CALL] agent/user joined via volume detection: remoteUid=$uid');
              _characterPresent = true;
              _startCallTimer();
              _setStatus(CallStatus.active, reason: 'remote audio volume');
            }
            final isSpeaking = volume > 8;
            _remoteAudioLevel = (volume / 100.0).clamp(0.0, 1.0);
            if (_characterSpeaking != isSpeaking) {
              _characterSpeaking = isSpeaking;
              if (isSpeaking) {
                _setConversationState(ConversationState.speaking);
              } else {
                _remoteAudioLevel = 0.0;
                _setConversationState(ConversationState.listening);
              }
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
          if (role == 'assistant' && (!_characterPresent || _status == CallStatus.connecting)) {
            debugPrint('[CALL] agent/user joined via transcript turn');
            _characterPresent = true;
            _startCallTimer();
            _setStatus(CallStatus.active, reason: 'assistant transcript');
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
          _setStatus(CallStatus.error, reason: message);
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
      _setStatus(CallStatus.error, reason: e.toString());
      rethrow;
    }
  }

  String detectLanguage(String text) {
    if (text.isEmpty) return 'english';
    if (RegExp(r'[\u0900-\u097F]').hasMatch(text)) return 'hindi';
    final lower = text.toLowerCase();
    final hinglishWords = [
      'haan', 'nahi', 'nahin', 'kya', 'kyu', 'kyun', 'kaise', 'bhai', 'yaar',
      'accha', 'achha', 'theek', 'thik', 'bol', 'bolo', 'karo', 'karenge',
      'raha', 'rahe', 'hai', 'hain', 'hota', 'hoti', 'waise', 'aaj', 'kal',
      'abhi', 'sahi', 'matlab', 'arrey', 'arey', 'batao', 'chal', 'chalo',
      'meri', 'mera', 'apna', 'hum', 'tum'
    ];
    final words = lower.split(RegExp(r'\s+'));
    int matchCount = 0;
    for (final w in words) {
      final clean = w.replaceAll(RegExp(r'[^a-zA-Z]'), '');
      if (hinglishWords.contains(clean)) {
        matchCount++;
      }
    }
    if (matchCount >= 2 || (words.isNotEmpty && matchCount / words.length >= 0.15)) {
      return 'hinglish';
    }
    return 'english';
  }

  void _processTurnEmotion(String text, String role) {
    final lower = text.toLowerCase();
    final prev = _currentEmotion;
    String detected = 'neutral';
    double rawIntensity = 0.35;
    String reason = 'normal_conversation';

    if (RegExp(r'\b(shut up|stupid|idiot|hate you|liar|useless|annoying|wrong|rubbish)\b').hasMatch(lower)) {
      detected = 'defensive';
      rawIntensity = 0.80;
      reason = 'hostile_or_conflict_interaction';
    } else if (RegExp(r'\b(sad|crying|depressed|grief|lost my|passed away|died|broken|funeral|heartbroken|awful|miserable|lonely|feeling down|hopeless|failed)\b').hasMatch(lower)) {
      detected = 'sad';
      rawIntensity = 0.75;
      reason = 'sad_situation_or_loss';
    } else if (RegExp(r'\b(got the job|promoted|promotion|won|celebrate|celebrating|huge news|finally|passed|accepted|congratulations|we did it|dream come true|nailed it|thrilled|super excited)\b').hasMatch(lower)) {
      detected = 'excited';
      rawIntensity = 0.85;
      reason = 'positive_user_achievement';
    } else if (RegExp(r'\b(haha|hahaha|lol|lmao|funny|hilarious|cracking up|joke|prank|ridiculous|rofl|bizarre)\b').hasMatch(lower)) {
      detected = 'amused';
      rawIntensity = 0.70;
      reason = 'funny_situation_or_banter';
    } else if (RegExp(r'\b(happy|glad|wonderful|good news|love this|great day|awesome|feeling good|blessed|thank you so much|appreciate)\b').hasMatch(lower)) {
      detected = 'happy';
      rawIntensity = 0.65;
      reason = 'warm_positive_interaction';
    }

    if (detected != 'neutral') {
      double intensity = rawIntensity;
      final char = _activeCharacter;
      if (char != null) {
        if (detected == 'amused' &&
            (char.personality.humor >= 0.7 ||
                char.personality.traits.any((t) => ['sarcastic', 'witty', 'playful'].contains(t.toLowerCase())))) {
          intensity = (intensity + 0.12).clamp(0.0, 1.0);
        } else if (detected == 'defensive' &&
            (char.personality.patience < 0.4 || char.personality.emotionalVolatility >= 0.7)) {
          intensity = (intensity + 0.15).clamp(0.0, 1.0);
        }
      }
      if (detected == prev) {
        intensity = (_emotionIntensity + 0.15).clamp(0.0, 1.0);
        reason = 'reinforced_$detected';
      }
      _currentEmotion = detected;
      _emotionIntensity = double.parse(intensity.toStringAsFixed(2));
    } else {
      if (_currentEmotion != 'neutral') {
        final decayed = _emotionIntensity - 0.18;
        if (decayed > 0.25) {
          _emotionIntensity = double.parse(decayed.toStringAsFixed(2));
          reason = 'decay_$_currentEmotion';
        } else {
          _currentEmotion = 'neutral';
          _emotionIntensity = 0.35;
          reason = 'settled_to_neutral';
        }
      }
    }

    debugPrint(
      '[EMOTION] previous=$prev detected=$_currentEmotion intensity=${_emotionIntensity.toStringAsFixed(2)} reason=$reason transition=$prev->$_currentEmotion',
    );
    notifyListeners();
  }

  void recordTranscriptTurn(String role, String text) {
    final trimmed = text.trim();
    if (trimmed.isNotEmpty) {
      _transcriptBuffer.add({'role': role, 'text': trimmed});

      // M6.15 Language logging
      final lang = detectLanguage(trimmed);
      debugPrint('[LANGUAGE] detected=$lang response=$lang');

      // M6.2 & M6.3 Emotion processing
      _processTurnEmotion(trimmed, role);
    }
  }

  void minimize() {
    if (isCallActive) {
      _setStatus(CallStatus.minimized);
    }
  }

  void restore(BuildContext context) {
    if (!isCallActive || _activeCharacter == null) return;
    _setStatus(CallStatus.active, reason: 'restore');

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => KinCallPage(
          character: _activeCharacter!,
        ),
      ),
    );
  }

  /// Centralized guard for starting or restoring calls from any UI screen.
  Future<void> initiateCall(
    BuildContext context,
    KinCharacter targetCharacter, {
    String? appIdOverride,
  }) async {
    if (!hasActiveCall) {
      final hasMic = await PermissionService.ensureMicrophonePermission(
        context,
        characterName: targetCharacter.name,
      );
      if (!hasMic || !context.mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => KinCallPage(
            character: targetCharacter,
            appId: appIdOverride,
          ),
        ),
      );
      return;
    }

    // Case A: Calling the SAME character that is already on call
    if (activeCharacterId == targetCharacter.id) {
      restore(context);
      return;
    }

    // Case B: Calling a DIFFERENT character while on an active/minimized call
    final currentName = activeCharacterName ?? 'another character';
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF16161A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: Text(
          "You're currently on a call with $currentName.",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'End your current call before calling ${targetCharacter.name}?',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop('cancel'),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop('return'),
            child: Text(
              'Return to $currentName',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogCtx).pop('end_and_call'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('End Call'),
          ),
        ],
      ),
    );

    if (!context.mounted) return;

    if (result == 'return') {
      restore(context);
    } else if (result == 'end_and_call') {
      await endCall();
      if (!context.mounted) return;
      final hasMic = await PermissionService.ensureMicrophonePermission(
        context,
        characterName: targetCharacter.name,
      );
      if (!hasMic || !context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => KinCallPage(
            character: targetCharacter,
            appId: appIdOverride,
          ),
        ),
      );
    }
  }

  /// Active call protection helper before deleting a character.
  Future<bool> checkCanDelete(BuildContext context, KinCharacter character) async {
    if (!isCharacterOnCall(character.id)) {
      return true;
    }

    final action = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF16161A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: Text(
          '${character.name} is currently on a call.',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'End the call before moving ${character.name} to the Bin.',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop('return'),
            child: const Text(
              'Return to Call',
              style: TextStyle(color: Colors.white),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogCtx).pop('end'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('End Call'),
          ),
        ],
      ),
    );

    if (action == 'return') {
      if (context.mounted) {
        restore(context);
      }
      return false;
    } else if (action == 'end') {
      await endCall();
      return true;
    }
    return false;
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
    debugPrint('[CALL] end requested');
    if (_status == CallStatus.idle ||
        _status == CallStatus.ending ||
        _status == CallStatus.ended) {
      debugPrint('[CALL] endCall ignored: status is already $_status');
      return;
    }

    _callGeneration++;
    _stopCallTimer();
    _setStatus(CallStatus.ending);

    final session = _currentSession;
    final turns = List<Map<String, String>>.from(_transcriptBuffer);

    // Agora leave is performed asynchronously so local end sound and UI teardown
    // never block or wait on Agora RTC engine or callbacks.
    debugPrint('[AGORA] leave requested');
    unawaited(() async {
      try {
        await _callService.leave();
      } catch (e) {
        debugPrint('[AGORA] leave error: $e');
      }
      debugPrint('[AGORA] leave completed');
    }());

    _setStatus(CallStatus.ended);
    _setStatus(CallStatus.idle);

    _activeCharacter = null;
    _currentSession = null;
    _transcriptBuffer.clear();
    _callSeconds = 0;
    _characterPresent = false;
    _characterSpeaking = false;
    _userSpeaking = false;
    notifyListeners();

    if (session != null) {
      debugPrint('[SESSION] backend end requested');
      unawaited(() async {
        try {
          await _runtimeApi.endSession(
            sessionId: session.sessionId,
            transcript: turns,
          );
          debugPrint('[SESSION] backend end completed');
        } catch (e) {
          debugPrint('[SESSION] backend end error: $e');
        }
      }());
    }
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
