import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class AgoraCallService {
  RtcEngine? _engine;

  bool _micEnabled = true;

  bool get micEnabled => _micEnabled;

  /// Requests microphone permission from the user if not already granted.
  static Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.status;
    if (status.isGranted) {
      return true;
    }
    final result = await Permission.microphone.request();
    return result.isGranted;
  }

  Future<void> join({
    required String appId,
    required String token,
    required String channel,
    required int uid,
    required void Function() onJoined,
    required void Function(int remoteUid) onRemoteUserJoined,
    required void Function(int remoteUid) onRemoteUserLeft,
    required void Function({required int uid, required int volume})
    onAudioVolume,
    required void Function(String message) onError,
  }) async {
    final hasMicPermission = await requestMicrophonePermission();
    debugPrint('[AGORA_CALL_SERVICE] join() called with appId=$appId, channel=$channel, uid=$uid, tokenLen=${token.length}, micPermission=$hasMicPermission');
    if (!hasMicPermission) {
      onError('Microphone permission not granted.');
      return;
    }

    debugPrint('[AGORA_CALL_SERVICE] Creating Agora RTC Engine...');
    final engine = createAgoraRtcEngine();
    _engine = engine;

    debugPrint('[AGORA_CALL_SERVICE] Calling RtcEngine.initialize(appId=$appId, profile=channelProfileCommunication)...');
    await engine.initialize(
      RtcEngineContext(
        appId: appId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),
    );
    debugPrint('[AGORA_CALL_SERVICE] RtcEngine.initialize() completed successfully.');

    debugPrint('[AGORA_CALL_SERVICE] Registering RtcEngineEventHandler...');
    engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) async {
          debugPrint(
            '[AGORA_CALL_SERVICE] CALLBACK onJoinChannelSuccess: '
            'channel=${connection.channelId} '
            'localUid=${connection.localUid} '
            'elapsed=$elapsed',
          );

          try {
            debugPrint('[AGORA_CALL_SERVICE] Calling setEnableSpeakerphone(true) inside onJoinChannelSuccess...');
            await engine.setEnableSpeakerphone(true);
            debugPrint('[AGORA_CALL_SERVICE] setEnableSpeakerphone(true) inside onJoinChannelSuccess succeeded.');
          } catch (e, st) {
            debugPrint('[AGORA_CALL_SERVICE] setEnableSpeakerphone(true) inside onJoinChannelSuccess FAILED: $e\n$st');
          }

          onJoined();
        },

        onUserJoined: (connection, remoteUid, elapsed) async {
          debugPrint(
            '[AGORA_CALL_SERVICE] CALLBACK onUserJoined: '
            'remoteUid=$remoteUid '
            'channel=${connection.channelId} '
            'elapsed=$elapsed',
          );

          try {
            debugPrint('[AGORA_CALL_SERVICE] Calling muteRemoteAudioStream(uid=$remoteUid, mute=false)...');
            await engine.muteRemoteAudioStream(uid: remoteUid, mute: false);
            debugPrint('[AGORA_CALL_SERVICE] muteRemoteAudioStream succeeded for remoteUid=$remoteUid');
          } catch (e, st) {
            debugPrint('[AGORA_CALL_SERVICE] muteRemoteAudioStream FAILED for remoteUid=$remoteUid: $e\n$st');
          }

          onRemoteUserJoined(remoteUid);
        },

        onUserOffline: (connection, remoteUid, reason) {
          debugPrint(
            '[AGORA_CALL_SERVICE] CALLBACK onUserOffline: '
            'remoteUid=$remoteUid '
            'channel=${connection.channelId} '
            'reason=$reason',
          );

          onRemoteUserLeft(remoteUid);
        },

        onConnectionStateChanged: (connection, state, reason) {
          debugPrint(
            '[AGORA_CALL_SERVICE] CALLBACK onConnectionStateChanged: '
            'channel=${connection.channelId} '
            'state=$state '
            'reason=$reason',
          );
        },

        onLeaveChannel: (connection, stats) {
          debugPrint(
            '[AGORA_CALL_SERVICE] CALLBACK onLeaveChannel: '
            'channel=${connection.channelId} '
            'duration=${stats.duration} '
            'txBytes=${stats.txBytes} '
            'rxBytes=${stats.rxBytes}',
          );
        },

        onAudioVolumeIndication:
            (connection, speakers, speakerNumber, totalVolume) {
              for (final speaker in speakers) {
                debugPrint(
                  '[AGORA_CALL_SERVICE] CALLBACK onAudioVolumeIndication: '
                  'uid=${speaker.uid} '
                  'volume=${speaker.volume}',
                );

                onAudioVolume(uid: speaker.uid!, volume: speaker.volume ?? 0);
              }
            },

        onAudioSubscribeStateChanged:
            (channel, remoteUid, oldState, newState, elapsed) {
              debugPrint(
                '[AGORA_CALL_SERVICE] CALLBACK onAudioSubscribeStateChanged: '
                'channel=$channel '
                'uid=$remoteUid '
                '$oldState -> $newState',
              );
            },

        onLocalAudioStateChanged: (connection, state, error) {
          debugPrint(
            '[AGORA_CALL_SERVICE] CALLBACK onLocalAudioStateChanged: '
            'channel=${connection.channelId} '
            'state=$state '
            'error=$error',
          );
        },

        onRemoteAudioStateChanged:
            (connection, remoteUid, state, reason, elapsed) {
              debugPrint(
                '[AGORA_CALL_SERVICE] CALLBACK onRemoteAudioStateChanged: '
                'channel=${connection.channelId} '
                'uid=$remoteUid '
                'state=$state '
                'reason=$reason '
                'elapsed=$elapsed',
              );
            },

        onError: (err, msg) {
          debugPrint('[AGORA_CALL_SERVICE] CALLBACK onError: code=$err, msg=$msg');
          onError('$err: $msg');
        },
      ),
    );
    debugPrint('[AGORA_CALL_SERVICE] RtcEngineEventHandler registered.');

    debugPrint('[AGORA_CALL_SERVICE] Calling engine.enableAudio()...');
    await engine.enableAudio();
    debugPrint('[AGORA_CALL_SERVICE] enableAudio() completed successfully.');

    debugPrint('[AGORA_CALL_SERVICE] Calling engine.enableAudioVolumeIndication(interval=200, smooth=3, reportVad=true)...');
    await engine.enableAudioVolumeIndication(
      interval: 200,
      smooth: 3,
      reportVad: true,
    );
    debugPrint('[AGORA_CALL_SERVICE] enableAudioVolumeIndication() completed.');

    debugPrint('[AGORA_CALL_SERVICE] Calling engine.joinChannel(tokenLen=${token.length}, channelId=$channel, uid=$uid)...');
    await engine.joinChannel(
      token: token,
      channelId: channel,
      uid: uid,
      options: const ChannelMediaOptions(
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
      ),
    );
    debugPrint('[AGORA_CALL_SERVICE] joinChannel() invocation returned Future.');
  }

  Future<void> setMicEnabled(bool enabled) async {
    final engine = _engine;

    if (engine == null) {
      debugPrint('[AGORA_CALL_SERVICE] setMicEnabled($enabled) ignored: _engine is null');
      return;
    }

    debugPrint('[AGORA_CALL_SERVICE] Calling muteLocalAudioStream(${!enabled})...');
    await engine.muteLocalAudioStream(!enabled);

    _micEnabled = enabled;

    debugPrint('[AGORA_CALL_SERVICE] MIC ${enabled ? 'ENABLED' : 'DISABLED'}');
  }

  Future<void> setSpeakerphoneEnabled(bool enabled) async {
    final engine = _engine;

    if (engine == null) {
      debugPrint('[AGORA_CALL_SERVICE] setSpeakerphoneEnabled($enabled) ignored: _engine is null');
      return;
    }

    try {
      debugPrint('[AGORA_CALL_SERVICE] Calling setEnableSpeakerphone($enabled)...');
      await engine.setEnableSpeakerphone(enabled);
      debugPrint('[AGORA_CALL_SERVICE] SPEAKERPHONE ${enabled ? 'ENABLED' : 'DISABLED'}');
    } catch (e, st) {
      debugPrint('[AGORA_CALL_SERVICE] setEnableSpeakerphone($enabled) FAILED: $e\n$st');
    }
  }

  Future<void> leave() async {
    debugPrint('[AGORA_CALL_SERVICE] leave() called! _engine is ${_engine == null ? 'NULL' : 'ACTIVE'}. Caller stack trace:\n${StackTrace.current}');
    final engine = _engine;

    if (engine == null) {
      debugPrint('[AGORA_CALL_SERVICE] leave() aborted: _engine already null');
      return;
    }

    try {
      debugPrint('[AGORA_CALL_SERVICE] Calling engine.leaveChannel()...');
      await engine.leaveChannel();
      debugPrint('[AGORA_CALL_SERVICE] engine.leaveChannel() completed successfully.');
    } catch (e, st) {
      debugPrint('[AGORA_CALL_SERVICE] engine.leaveChannel() threw exception: $e\n$st');
    }

    try {
      debugPrint('[AGORA_CALL_SERVICE] Calling engine.release()...');
      await engine.release();
      debugPrint('[AGORA_CALL_SERVICE] engine.release() completed successfully.');
    } catch (e, st) {
      debugPrint('[AGORA_CALL_SERVICE] engine.release() threw exception: $e\n$st');
    }

    _engine = null;
    _micEnabled = true;
    debugPrint('[AGORA_CALL_SERVICE] leave() cleanup finished.');
  }
}
