import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kin/features/call/agora_call_service.dart';
import 'package:kin/features/call/call_session_manager.dart';
import 'package:kin/features/call/call_sound_service.dart';
import 'package:kin/features/call/runtime_api.dart';
import 'package:kin/features/character/bin_page.dart';
import 'package:kin/features/character/character_api.dart';
import 'package:kin/models/kin_character.dart';

class MockAgoraCallService extends AgoraCallService {
  bool leaveCalled = false;

  @override
  Future<void> join({
    required String appId,
    required String token,
    required String channel,
    required int uid,
    required void Function() onJoined,
    required void Function(int remoteUid) onRemoteUserJoined,
    required void Function(int remoteUid) onRemoteUserLeft,
    required void Function({required int uid, required int volume}) onAudioVolume,
    required void Function(String message) onError,
    void Function(String role, String text)? onTranscriptTurn,
  }) async {
    onJoined();
  }

  @override
  Future<void> leave() async {
    leaveCalled = true;
  }
}

class MockRuntimeApi extends RuntimeApi {
  @override
  Future<RuntimeSession> createSession({
    required String characterId,
    String userId = 'default_user',
  }) async {
    return RuntimeSession(
      sessionId: 'session-$characterId',
      agentId: 'agent-$characterId',
      characterId: characterId,
      characterName: characterId == 'char-maya' ? 'Maya' : 'Alex',
      channel: 'test-chan',
      uid: 1001,
      rtcToken: 'mock-token',
      appId: 'mock-app-id',
    );
  }

  @override
  Future<Map<String, dynamic>> endSession({
    required String sessionId,
    List<Map<String, String>> transcript = const [],
  }) async {
    return {'status': 'ok'};
  }
}

class MockCallSoundService extends CallSoundService {
  @override
  Future<void> playConnecting() async {}
  @override
  Future<void> stopConnecting() async {}
  @override
  Future<void> playConnected() async {}
  @override
  Future<void> playCallEnded() async {}
  @override
  Future<void> stopAll() async {}
}

KinCharacter _makeCharacter(String id, String name, {String? deletedAt}) {
  return KinCharacter(
    id: id,
    name: name,
    role: 'Teacher',
    appearance: 'Friendly person',
    personality: const Personality(traits: ['friendly']),
    story: const Story(
      backstory: 'A great teacher',
      relationships: [],
      experiences: [],
      goals: [],
    ),
    behavior: const Behavior(
      rules: [],
      likes: [],
      dislikes: [],
      triggers: [],
      boundaries: [],
    ),
    secrets: const [],
    voice: const VoiceProfile(
      provider: 'gemini',
      voiceId: 'Aoede',
      description: 'Clear voice',
      accent: 'Neutral',
      tone: 'Friendly',
      speakingStyle: 'Natural',
    ),
    languages: const ['en'],
    state: const CharacterState(),
    deletedAt: deletedAt,
  );
}

void main() {
  final maya = _makeCharacter('char-maya', 'Maya');
  final alex = _makeCharacter('char-alex', 'Alex');

  late MockAgoraCallService mockAgora;
  late MockRuntimeApi mockRuntime;
  late MockCallSoundService mockSound;

  setUp(() {
    mockAgora = MockAgoraCallService();
    mockRuntime = MockRuntimeApi();
    mockSound = MockCallSoundService();

    final manager = CallSessionManager.instance;
    manager.resetForTesting();
    manager.callServiceForTesting = mockAgora;
    manager.runtimeApiForTesting = mockRuntime;
    manager.soundServiceForTesting = mockSound;
  });

  tearDown(() {
    CallSessionManager.instance.resetForTesting();
  });

  group('CallSessionManager Global Call Guards & Single-Active-Call', () {
    testWidgets('Initiating call when idle starts call for target character', (tester) async {
      final manager = CallSessionManager.instance;
      expect(manager.hasActiveCall, isFalse);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => manager.initiateCall(context, maya),
              child: const Text('Start Maya Call'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Start Maya Call'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(manager.hasActiveCall, isTrue);
      expect(manager.activeCharacterId, equals('char-maya'));
      expect(manager.isCharacterOnCall('char-maya'), isTrue);
      expect(manager.isCharacterOnCall('char-alex'), isFalse);
    });

    testWidgets('Initiating call to the SAME character restores without confirmation dialog', (tester) async {
      final manager = CallSessionManager.instance;

      // Set state to minimized call with Maya directly
      manager.setStateForTesting(character: maya, status: CallStatus.minimized);
      expect(manager.isCharacterOnCall('char-maya'), isTrue);
      expect(manager.isMinimized, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => manager.initiateCall(context, maya),
              child: const Text('Call Maya'),
            ),
          ),
        ),
      );

      // Tap Call Maya -> restores without dialog
      await tester.tap(find.text('Call Maya'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.textContaining('End your current call before calling'), findsNothing);
      expect(manager.status, equals(CallStatus.active));
      expect(manager.activeCharacterId, equals('char-maya'));
    });

    testWidgets('Initiating call to DIFFERENT character shows confirmation dialog with names', (tester) async {
      final manager = CallSessionManager.instance;

      // Set state to active/minimized call with Maya
      manager.setStateForTesting(character: maya, status: CallStatus.minimized);
      expect(manager.isCharacterOnCall('char-maya'), isTrue);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => manager.initiateCall(context, alex),
              child: const Text('Call Alex'),
            ),
          ),
        ),
      );

      // Try calling Alex while Maya is active
      await tester.tap(find.text('Call Alex'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify confirmation dialog title and content
      expect(find.text("You're currently on a call with Maya."), findsOneWidget);
      expect(
        find.text('End your current call before calling Alex?'),
        findsOneWidget,
      );
      expect(find.text('Return to Maya'), findsOneWidget);
      expect(find.text('End Call'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Tap Cancel -> Maya remains active
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(manager.activeCharacterId, equals('char-maya'));
      expect(manager.hasActiveCall, isTrue);
    });

    testWidgets('Selecting "End Call" on confirmation ends current call and switches to target', (tester) async {
      final manager = CallSessionManager.instance;

      // Set state to active/minimized call with Maya
      manager.setStateForTesting(character: maya, status: CallStatus.minimized);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => manager.initiateCall(context, alex),
              child: const Text('Call Alex'),
            ),
          ),
        ),
      );

      // Try calling Alex
      await tester.tap(find.text('Call Alex'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Tap End Call
      await tester.tap(find.text('End Call'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Agora leave was called for Maya
      expect(mockAgora.leaveCalled, isTrue);
    });
  });

  group('Active Call Deletion Protection (checkCanDelete)', () {
    testWidgets('checkCanDelete returns true immediately if character not on call', (tester) async {
      final manager = CallSessionManager.instance;
      late bool result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await manager.checkCanDelete(context, alex);
              },
              child: const Text('Check Alex'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Check Alex'));
      await tester.pump();

      expect(result, isTrue);
      expect(find.textContaining('currently on a call'), findsNothing);
    });

    testWidgets('checkCanDelete blocks deletion and shows warning dialog when character is on active call', (tester) async {
      final manager = CallSessionManager.instance;
      bool? result;

      // Set Maya on minimized call
      manager.setStateForTesting(character: maya, status: CallStatus.minimized);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await manager.checkCanDelete(context, maya);
              },
              child: const Text('Delete Maya'),
            ),
          ),
        ),
      );

      // Try deleting Maya
      await tester.tap(find.text('Delete Maya'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Dialog is shown
      expect(find.text('Maya is currently on a call.'), findsOneWidget);
      expect(
        find.text('End the call before moving Maya to the Bin.'),
        findsOneWidget,
      );
      expect(find.text('Return to Call'), findsOneWidget);
      expect(find.text('End Call'), findsOneWidget);

      // User chooses Return to Call
      await tester.tap(find.text('Return to Call'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(result, isFalse);
      expect(manager.hasActiveCall, isTrue);
    });

    testWidgets('checkCanDelete ends call and returns true when user selects End Call', (tester) async {
      final manager = CallSessionManager.instance;
      bool? result;

      // Set Maya on active call
      manager.setStateForTesting(character: maya, status: CallStatus.active);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await manager.checkCanDelete(context, maya);
              },
              child: const Text('Delete Maya'),
            ),
          ),
        ),
      );

      // Try deleting Maya
      await tester.tap(find.text('Delete Maya'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // User selects End Call
      await tester.tap(find.text('End Call'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(result, isTrue);
      expect(manager.hasActiveCall, isFalse);
    });
  });

  group('KinCharacter Soft Delete Model', () {
    test('isInBin is false when deletedAt is null', () {
      final character = _makeCharacter('char-1', 'Active Character');
      expect(character.deletedAt, isNull);
      expect(character.isInBin, isFalse);
    });

    test('isInBin is true when deletedAt is set and preserves across json', () {
      final character = _makeCharacter(
        'char-deleted',
        'Deleted Character',
        deletedAt: '2026-09-28T22:00:00Z',
      );
      expect(character.isInBin, isTrue);

      final json = character.toJson();
      expect(json['deleted_at'], equals('2026-09-28T22:00:00Z'));

      final reconstructed = KinCharacter.fromJson(json);
      expect(reconstructed.deletedAt, equals('2026-09-28T22:00:00Z'));
      expect(reconstructed.isInBin, isTrue);
    });
  });

  group('KinBinPage Widget Tests', () {
    testWidgets('renders empty state when bin is empty', (tester) async {
      final mockApi = MockCharacterApi(binItems: []);

      await tester.pumpWidget(
        MaterialApp(
          home: KinBinPage(api: mockApi),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Bin is empty'), findsOneWidget);
      expect(find.text('Empty Bin'), findsNothing);
    });

    testWidgets('renders deleted characters with Restore and Delete Permanently', (tester) async {
      final trashedMaya = _makeCharacter('char-maya', 'Maya');
      final mockApi = MockCharacterApi(binItems: [trashedMaya]);

      await tester.pumpWidget(
        MaterialApp(
          home: KinBinPage(api: mockApi),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Bin (1)'), findsOneWidget);
      expect(find.text('Maya'), findsOneWidget);
      expect(find.text('Restore'), findsOneWidget);
      expect(find.byIcon(Icons.delete_forever_rounded), findsOneWidget);
      expect(find.text('Empty Bin'), findsOneWidget);

      // Tap restore
      await tester.tap(find.text('Restore'));
      await tester.pump();
      expect(mockApi.restoreCalled, isTrue);
    });
  });
}

class MockCharacterApi extends CharacterApi {
  List<KinCharacter> binItems;
  bool restoreCalled = false;
  bool permanentDeleteCalled = false;
  bool emptyBinCalled = false;

  MockCharacterApi({this.binItems = const []});

  @override
  Future<List<KinCharacter>> listBin() async => binItems;

  @override
  Future<KinCharacter> restoreCharacter(String characterId) async {
    restoreCalled = true;
    return binItems.firstWhere((c) => c.id == characterId);
  }

  @override
  Future<bool> permanentlyDeleteCharacter(String characterId) async {
    permanentDeleteCalled = true;
    return true;
  }

  @override
  Future<int> emptyBin() async {
    emptyBinCalled = true;
    final count = binItems.length;
    binItems = [];
    return count;
  }
}

