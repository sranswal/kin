import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kin/features/call/call_session_manager.dart';
import 'package:kin/features/call/call_sound_service.dart';
import 'package:kin/features/call/minimized_call_banner.dart';
import 'package:kin/models/kin_character.dart';


void main() {
  final testCharacter = KinCharacter(
    id: 'char-test-01',
    name: 'Anya',
    role: 'Astronomer',
    appearance: 'A curious scientist',
    personality: const Personality(traits: ['curious', 'witty']),
    story: const Story(
      backstory: 'Studies distant galaxies',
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
      description: 'Clear gentle voice',
      accent: 'Neutral',
      tone: 'Curious',
      speakingStyle: 'Thoughtful',
    ),
    languages: const ['English'],
    state: const CharacterState(),
  );

  group('CallSessionManager', () {
    test('initial state is idle', () {
      final manager = CallSessionManager.instance;
      expect(manager.status, equals(CallStatus.idle));
      expect(manager.isCallActive, isFalse);
      expect(manager.isMinimized, isFalse);
      expect(manager.callSeconds, equals(0));
      expect(manager.formattedCallTime, equals('00:00'));
    });

    test('records transcript turns properly', () {
      final manager = CallSessionManager.instance;
      manager.recordTranscriptTurn('user', 'Hello there');
      manager.recordTranscriptTurn('assistant', 'Hey! Welcome.');
      // Should not throw and manages buffer internally
    });

    test('endCall is idempotent and transitions without going to connecting', () async {
      final manager = CallSessionManager.instance;
      manager.resetForTesting();
      manager.setStateForTesting(
        character: testCharacter,
        status: CallStatus.active,
      );

      final statesObserved = <CallStatus>[];
      void listener() {
        statesObserved.add(manager.status);
      }
      manager.addListener(listener);

      // Call endCall
      await manager.endCall();

      // Verify that connecting was NEVER observed during teardown
      expect(statesObserved.contains(CallStatus.connecting), isFalse);
      expect(statesObserved.contains(CallStatus.ending), isTrue);
      expect(manager.status, equals(CallStatus.idle));

      // Second call to endCall should be a safe no-op
      await manager.endCall();
      expect(manager.status, equals(CallStatus.idle));

      manager.removeListener(listener);
      manager.resetForTesting();
    });

    test('startCall is rejected when status is ending or ended', () async {
      final manager = CallSessionManager.instance;
      manager.resetForTesting();
      manager.setStateForTesting(
        character: testCharacter,
        status: CallStatus.ending,
      );

      // Attempt to start call while ending
      await manager.startCall(testCharacter);
      // Status must remain ending, not revert to connecting
      expect(manager.status, equals(CallStatus.ending));

      manager.resetForTesting();
    });

    test('CallSoundService handles all lifecycle calls gracefully without throwing', () async {
      final soundService = CallSoundService.noop();
      await soundService.playConnecting();
      await soundService.stopConnecting();
      await soundService.playCallEnded();
      await soundService.stopAll();
      soundService.dispose();
    });
  });

  group('MinimizedCallBanner Widget', () {
    testWidgets('renders nothing when not minimized or idle', (tester) async {
      final manager = CallSessionManager.instance;
      manager.resetForTesting();

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            bottomNavigationBar: MinimizedCallBanner(),
          ),
        ),
      );

      expect(find.byType(MinimizedCallBanner), findsOneWidget);
      expect(find.byType(InkWell), findsNothing);
      expect(find.text('In call'), findsNothing);
    });

    testWidgets('renders character name and time when minimized', (tester) async {
      final manager = CallSessionManager.instance;
      manager.setStateForTesting(
        character: testCharacter,
        status: CallStatus.minimized,
        seconds: 75,
        characterSpeaking: true,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            bottomNavigationBar: MinimizedCallBanner(),
          ),
        ),
      );

      expect(find.text('Anya'), findsOneWidget);
      expect(find.textContaining('01:15'), findsOneWidget);
      expect(find.byIcon(Icons.call_end), findsOneWidget);

      manager.resetForTesting();
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            bottomNavigationBar: MinimizedCallBanner(),
          ),
        ),
      );
      expect(find.byType(InkWell), findsNothing);
    });
  });

}
