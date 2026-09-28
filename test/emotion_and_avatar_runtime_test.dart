import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kin/features/call/call_session_manager.dart';
import 'package:kin/features/call/kin_call_page.dart';
import 'package:kin/models/kin_character.dart';

void main() {
  KinCharacter makeTestCharacter({
    String id = 'char-maya',
    String name = 'Maya',
    String role = 'Language Teacher',
    List<String> traits = const ['friendly', 'caring', 'patient'],
    List<String> languages = const ['English', 'Hindi'],
  }) {
    return KinCharacter(
      id: id,
      name: name,
      role: role,
      appearance: 'Warm smiling teacher with spectacles',
      personality: Personality(traits: traits),
      story: const Story(backstory: 'Passionate teacher', relationships: [], experiences: [], goals: []),
      behavior: const Behavior(rules: [], likes: ['books', 'tea'], dislikes: ['rudeness'], triggers: [], boundaries: []),
      secrets: const [],
      voice: const VoiceProfile(
        provider: 'gemini',
        voiceId: 'Aoede',
        description: 'Warm voice',
        accent: 'Neutral',
        tone: 'Warm',
        speakingStyle: 'Conversational',
      ),
      languages: languages,
      state: const CharacterState(),
    );
  }

  group('CallSessionManager - Conversational State & Emotion Engine', () {
    late CallSessionManager manager;

    setUp(() {
      manager = CallSessionManager.instance;
      manager.resetForTesting();
    });

    test('Conversational state transitions: idle -> listening -> thinking -> speaking -> listening', () {
      expect(manager.conversationState, ConversationState.idle);

      // 1. User starts speaking -> listening
      manager.setStateForTesting(
        character: makeTestCharacter(),
        status: CallStatus.active,
      );
      manager.setConversationStateForTesting(ConversationState.listening);
      expect(manager.conversationState, ConversationState.listening);

      // 2. User stops speaking -> thinking
      manager.setConversationStateForTesting(ConversationState.thinking);
      expect(manager.conversationState, ConversationState.thinking);

      // 3. Character starts speaking -> speaking
      manager.setConversationStateForTesting(ConversationState.speaking);
      expect(manager.conversationState, ConversationState.speaking);

      // 4. Character finishes speaking -> listening
      manager.setConversationStateForTesting(ConversationState.listening);
      expect(manager.conversationState, ConversationState.listening);
    });

    test('Emotion detection from transcript turns and momentum/decay', () {
      manager.setStateForTesting(
        character: makeTestCharacter(),
        status: CallStatus.active,
      );

      // 1. Positive achievement -> excited
      manager.recordTranscriptTurn('user', 'I finally got the job! We did it!');
      expect(manager.currentEmotion, 'excited');
      expect(manager.emotionIntensity, greaterThanOrEqualTo(0.80));

      // 2. Unreinforced neutral turn -> gradual decay
      final prevIntensity = manager.emotionIntensity;
      manager.recordTranscriptTurn('user', 'What time is it right now?');
      expect(manager.currentEmotion, 'excited');
      expect(manager.emotionIntensity, lessThan(prevIntensity));

      // 3. Funny banter -> amused
      manager.recordTranscriptTurn('assistant', 'Haha that joke was hilarious, you crack me up!');
      expect(manager.currentEmotion, 'amused');
      expect(manager.emotionIntensity, greaterThanOrEqualTo(0.65));

      // 4. Sadness -> sad
      manager.recordTranscriptTurn('user', 'I lost my dog yesterday and I am heartbroken and crying.');
      expect(manager.currentEmotion, 'sad');
      expect(manager.emotionIntensity, greaterThanOrEqualTo(0.70));

      // 5. Hostility -> defensive
      manager.recordTranscriptTurn('user', 'Shut up you stupid idiot, you are wrong.');
      expect(manager.currentEmotion, 'defensive');
      expect(manager.emotionIntensity, greaterThanOrEqualTo(0.75));
    });

    test('Language detection accurately identifies English, Hindi, and Hinglish', () {
      expect(manager.detectLanguage('Good morning! How are you doing today?'), 'english');
      expect(manager.detectLanguage('Haan yaar, kal baat karte hain, aaj kaafi kaam hai.'), 'hinglish');
      expect(manager.detectLanguage('नमस्ते, आप कैसे हैं?'), 'hindi');
    });
  });

  group('Dynamic Avatar UI & All Emotion Visuals', () {
    late CallSessionManager manager;

    setUp(() {
      manager = CallSessionManager.instance;
      manager.resetForTesting();
    });

    for (final emotion in ['neutral', 'happy', 'amused', 'sad', 'defensive', 'excited']) {
      testWidgets('KinCallPage renders dynamic avatar and emotion badge for "$emotion"', (tester) async {
        final character = makeTestCharacter();
        manager.setStateForTesting(
          character: character,
          status: CallStatus.active,
          currentEmotion: emotion,
          emotionIntensity: 0.80,
          conversationState: ConversationState.speaking,
          remoteAudioLevel: 0.6,
        );

        // Test on narrow screen (320px) to verify zero overflow
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            home: KinCallPage(character: character),
          ),
        );

        await tester.pump();

        // Verify page rendered
        expect(find.text(character.name), findsOneWidget);
        expect(find.text(character.role), findsOneWidget);

        // Verify no RenderFlex overflow
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('KinCallPage displays conversational states correctly: speaking, thinking, listening', (tester) async {
      final character = makeTestCharacter();
      manager.setStateForTesting(
        character: character,
        status: CallStatus.active,
        characterPresent: true,
      );

      // Speaking state
      manager.setStateForTesting(conversationState: ConversationState.speaking);
      await tester.pumpWidget(
        MaterialApp(
          home: KinCallPage(character: character),
        ),
      );
      await tester.pump();
      expect(find.textContaining('is speaking'), findsOneWidget);

      // Thinking state
      manager.setStateForTesting(conversationState: ConversationState.thinking);
      await tester.pumpWidget(
        MaterialApp(
          home: KinCallPage(character: character),
        ),
      );
      await tester.pump();
      expect(find.textContaining('is thinking'), findsOneWidget);

      // Listening state
      manager.setStateForTesting(conversationState: ConversationState.listening);
      await tester.pumpWidget(
        MaterialApp(
          home: KinCallPage(character: character),
        ),
      );
      await tester.pump();
      expect(find.textContaining('Listening'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });
}
