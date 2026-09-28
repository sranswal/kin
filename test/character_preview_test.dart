import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kin/features/character_creation/character_preview_page.dart';
import 'package:kin/models/kin_character.dart';

void main() {
  final sampleCharacter = KinCharacter(
    id: 'char-test-vikram',
    name: 'Vikram',
    age: 32,
    role: 'Neighborhood Barber',
    appearance: 'A barber with stylish haircut',
    personality: const Personality(
      traits: ['friendly', 'candid', 'conversational'],
      humor: 0.7,
      confidence: 0.8,
      empathy: 0.8,
      patience: 0.7,
      emotionalVolatility: 0.3,
    ),
    story: const Story(
      backstory: 'Runs a vintage barbershop in Bandra.',
      relationships: [],
      experiences: ['Gives great hair advice'],
      goals: ['Keep customers looking sharp'],
    ),
    behavior: const Behavior(
      rules: ['Keep responses conversational'],
      likes: ['cutting hair', 'cricket', 'chai'],
      dislikes: ['being late', 'bad weather'],
      triggers: [],
      boundaries: ['stay professional with clients'],
    ),
    secrets: const [],
    voice: const VoiceProfile(
      provider: 'gemini',
      voiceId: 'Aoede',
      tone: 'Warm & Friendly',
      speakingStyle: 'Casual Indian English',
      accent: 'Indian',
      energy: 0.8,
      speed: 1.0,
      description: 'Warm and authentic barber voice.',
    ),
    languages: const ['English', 'Hindi'],
    state: const CharacterState(
      currentEmotion: 'neutral',
      emotionalIntensity: 0.5,
      relationshipScore: 0.5,
    ),
  );

  testWidgets('CharacterPreviewPage renders identity, relationship card and metrics',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: CharacterPreviewPage(character: sampleCharacter),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Character Identity
    expect(find.text('Vikram'), findsOneWidget);
    expect(find.text('32 · Neighborhood Barber'), findsOneWidget);

    // 2. Relationship & Connection Card
    expect(find.text('Relationship & Connection'), findsOneWidget);
    expect(find.text('Trust'), findsOneWidget);
    expect(find.text('Familiarity'), findsOneWidget);
    expect(find.text('Affection'), findsOneWidget);
    expect(find.text('Respect'), findsOneWidget);
    expect(find.text('Tension'), findsOneWidget);

    // 3. Personality Traits
    expect(find.text('friendly'), findsOneWidget);
    expect(find.text('candid'), findsOneWidget);

    // 4. Edit Persona button is present
    expect(find.text('Edit Persona'), findsOneWidget);
    expect(find.text('Talk to Vikram'), findsOneWidget);
  });

  testWidgets('Edit Persona modal opens and displays editable attributes',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: CharacterPreviewPage(character: sampleCharacter),
      ),
    );
    await tester.pumpAndSettle();

    // Tap "Edit Persona"
    await tester.tap(find.text('Edit Persona'));
    await tester.pumpAndSettle();

    // Verify modal is displayed
    expect(find.text('Edit Vikram'), findsOneWidget);
    expect(find.text('Profession / Role (Sets Knowledge Boundaries)'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
  });
}
