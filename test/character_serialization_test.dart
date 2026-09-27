import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:kin/models/kin_character.dart';

void main() {
  test('KinCharacter round-trip JSON serialization and deserialization', () {
    final original = KinCharacter(
      id: 'maya-teacher-002',
      name: 'Maya',
      age: 30,
      role: 'Language Teacher',
      appearance: 'Warm smile with glasses.',
      personality: const Personality(
        traits: ['calm', 'patient', 'empathetic'],
        humor: 0.4,
        confidence: 0.85,
        empathy: 0.95,
        patience: 0.9,
        emotionalVolatility: 0.2,
      ),
      story: const Story(
        backstory: 'A dedicated educator exploring world literature.',
        relationships: ['Mentor to user'],
        experiences: ['Lived abroad'],
        goals: ['Help students express themselves'],
      ),
      behavior: const Behavior(
        rules: ['Speak clearly', 'Be patient'],
        likes: ['Books', 'Tea'],
        dislikes: ['Dishonesty'],
        triggers: ['Bullying'],
        boundaries: ['Keep professional'],
      ),
      secrets: const ['Has stage fright'],
      voice: const VoiceProfile(
        description: 'Warm and comforting',
        accent: 'Neutral',
        tone: 'Warm and soothing',
        speakingStyle: 'Thoughtful',
        energy: 0.6,
        speed: 0.95,
      ),
      languages: const ['English', 'Spanish', 'Hindi'],
      state: const CharacterState(
        currentEmotion: 'calm',
        emotionalIntensity: 0.2,
        relationshipScore: 0.7,
        memories: ['First conversation with user'],
      ),
    );

    final jsonMap = original.toJson();
    final jsonString = jsonEncode(jsonMap);
    final decodedMap = jsonDecode(jsonString) as Map<String, dynamic>;
    final reconstructed = KinCharacter.fromJson(decodedMap);

    expect(reconstructed.id, original.id);
    expect(reconstructed.name, original.name);
    expect(reconstructed.age, original.age);
    expect(reconstructed.role, original.role);
    expect(reconstructed.appearance, original.appearance);
    expect(reconstructed.personality.traits, original.personality.traits);
    expect(reconstructed.personality.empathy, original.personality.empathy);
    expect(reconstructed.personality.emotionalVolatility,
        original.personality.emotionalVolatility);
    expect(reconstructed.story.backstory, original.story.backstory);
    expect(reconstructed.behavior.rules, original.behavior.rules);
    expect(reconstructed.secrets, original.secrets);
    expect(reconstructed.voice.speakingStyle, original.voice.speakingStyle);
    expect(reconstructed.voice.speed, original.voice.speed);
    expect(reconstructed.languages, original.languages);
    expect(reconstructed.state.currentEmotion, original.state.currentEmotion);
    expect(reconstructed.state.relationshipScore,
        original.state.relationshipScore);
    expect(reconstructed.state.memories, original.state.memories);
  });
}
