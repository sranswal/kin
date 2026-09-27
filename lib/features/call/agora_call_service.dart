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
    if (!hasMicPermission) {
      onError('Microphone permission not granted.');
      return;
    }

    final engine = createAgoraRtcEngine();
    _engine = engine;

    await engine.initialize(
      RtcEngineContext(
        appId: appId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),
    );

    engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) async {
          await engine.setEnableSpeakerphone(true);

          debugPrint(
            'AGORA JOINED '
            'channel=${connection.channelId} '
            'localUid=${connection.localUid}',
          );

          onJoined();
        },

        onUserJoined: (connection, remoteUid, elapsed) async {
          debugPrint(
            'AGORA REMOTE JOINED '
            'remoteUid=$remoteUid '
            'channel=${connection.channelId}',
          );

          await engine.muteRemoteAudioStream(uid: remoteUid, mute: false);

          onRemoteUserJoined(remoteUid);
        },

        onUserOffline: (connection, remoteUid, reason) {
          debugPrint(
            'AGORA REMOTE LEFT '
            'remoteUid=$remoteUid '
            'reason=$reason',
          );

          onRemoteUserLeft(remoteUid);
        },

        onAudioVolumeIndication:
            (connection, speakers, speakerNumber, totalVolume) {
              for (final speaker in speakers) {
                debugPrint(
                  'AUDIO uid=${speaker.uid} '
                  'volume=${speaker.volume}',
                );

                onAudioVolume(uid: speaker.uid!, volume: speaker.volume ?? 0);
              }
            },

        onAudioSubscribeStateChanged:
            (channel, remoteUid, oldState, newState, elapsed) {
              debugPrint(
                'AUDIO SUBSCRIBE '
                'uid=$remoteUid '
                '$oldState -> $newState',
              );
            },

        onLocalAudioStateChanged: (connection, state, error) {
          debugPrint(
            'LOCAL AUDIO '
            'state=$state '
            'error=$error',
          );
        },

        onRemoteAudioStateChanged:
            (connection, remoteUid, state, reason, elapsed) {
              debugPrint(
                'REMOTE AUDIO STATE '
                'uid=$remoteUid '
                'state=$state '
                'reason=$reason',
              );
            },

        onError: (err, msg) {
          debugPrint('AGORA ERROR $err $msg');

          onError('$err: $msg');
        },
      ),
    );

    await engine.enableAudio();

    await engine.setEnableSpeakerphone(true);

    await engine.enableAudioVolumeIndication(
      interval: 200,
      smooth: 3,
      reportVad: true,
    );

    await engine.joinChannel(
      token: token,
      channelId: channel,
      uid: uid,
      options: const ChannelMediaOptions(
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
      ),
    );
  }

  Future<void> setMicEnabled(bool enabled) async {
    final engine = _engine;

    if (engine == null) {
      return;
    }

    await engine.muteLocalAudioStream(!enabled);

    _micEnabled = enabled;

    debugPrint('MIC ${enabled ? 'ENABLED' : 'DISABLED'}');
  }

  Future<void> setSpeakerphoneEnabled(bool enabled) async {
    final engine = _engine;

    if (engine == null) {
      return;
    }

    await engine.setEnableSpeakerphone(enabled);

    debugPrint('SPEAKERPHONE ${enabled ? 'ENABLED' : 'DISABLED'}');
  }

  Future<void> leave() async {
    final engine = _engine;

    if (engine == null) {
      return;
    }

    await engine.leaveChannel();
    await engine.release();

    _engine = null;
    _micEnabled = true;
  }
}
