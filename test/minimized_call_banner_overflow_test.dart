import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kin/features/call/call_session_manager.dart';
import 'package:kin/features/call/minimized_call_banner.dart';
import 'package:kin/models/kin_character.dart';

void main() {
  KinCharacter makeCharacter({
    required String id,
    required String name,
    required String role,
  }) {
    return KinCharacter(
      id: id,
      name: name,
      role: role,
      appearance: 'Researcher with glasses',
      personality: const Personality(traits: ['scholarly', 'meticulous']),
      story: const Story(backstory: '', relationships: [], experiences: [], goals: []),
      behavior: const Behavior(rules: [], likes: [], dislikes: [], triggers: [], boundaries: []),
      secrets: const [],
      voice: const VoiceProfile(provider: 'gemini', voiceId: 'Aoede', description: '', accent: '', tone: '', speakingStyle: ''),
      languages: const ['English'],
      state: const CharacterState(),
    );
  }

  testWidgets('MinimizedCallBanner renders without overflow on narrow screens with long name and duration', (tester) async {
    final longNameChar = makeCharacter(
      id: 'char-long',
      name: 'Dr. Alexander Montgomery III, Senior Astrobiologist',
      role: 'Chief of Planetary Biology and Exo-Atmospheric Exploration',
    );

    final manager = CallSessionManager.instance;
    manager.resetForTesting();
    manager.setStateForTesting(
      character: longNameChar,
      status: CallStatus.minimized,
      seconds: 3665, // 1:01:05
    );

    // Test on very narrow device width (320px)
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) {
          return Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (context) => Stack(
                  children: [
                    ?child,
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: MinimizedCallBanner(),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        home: const Scaffold(body: Center(child: Text('Home Page'))),
      ),
    );

    await tester.pump();

    // Verify banner is rendered
    expect(find.byType(MinimizedCallBanner), findsOneWidget);
    expect(find.textContaining('Dr. Alexander Montgomery III'), findsOneWidget);
    expect(find.textContaining('On call'), findsOneWidget);
    expect(find.byIcon(Icons.call_end), findsOneWidget);

    // Verify no RenderFlex overflow exception
    expect(tester.takeException(), isNull);
  });
}
