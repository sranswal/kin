import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kin/features/character/character_creation_api.dart';
import 'package:kin/features/character_creation/character_creation_page.dart';

void main() {
  testWidgets('CharacterCreationPage renders voice button and hero prompt',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: CharacterCreationPage(),
      ),
    );

    expect(find.text('Create your KIN.'), findsOneWidget);
    expect(find.text('Tell me who you want to meet.'), findsOneWidget);
    expect(find.text('Tap to start talking'), findsOneWidget);
    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
    expect(find.text('Or describe with text'), findsOneWidget);
  });

  test('CharacterCreationApi.resolveMediaType resolves correct audio MIME types', () {
    expect(CharacterCreationApi.resolveMediaType('test.m4a').toString(), 'audio/m4a');
    expect(CharacterCreationApi.resolveMediaType('/path/to/recording.mp4').toString(), 'audio/mp4');
    expect(CharacterCreationApi.resolveMediaType('speech.wav').toString(), 'audio/wav');
    expect(CharacterCreationApi.resolveMediaType('sample.aac').toString(), 'audio/aac');
    expect(CharacterCreationApi.resolveMediaType('voice.webm').toString(), 'audio/webm');
    expect(CharacterCreationApi.resolveMediaType('clip.mp3').toString(), 'audio/mpeg');
    expect(CharacterCreationApi.resolveMediaType('sound.ogg').toString(), 'audio/ogg');
    expect(CharacterCreationApi.resolveMediaType('unknown_file').toString(), 'audio/m4a');
  });

  testWidgets('Text fallback toggles input and displays hint', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: CharacterCreationPage(),
      ),
    );

    // Toggle open text fallback
    await tester.tap(find.text('Or describe with text'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    expect(find.text('Hide text input'), findsOneWidget);

    // Enter text
    await tester.enterText(find.byType(TextField), 'A fiery Italian pizza chef');
    await tester.pump();
    expect(find.text('A fiery Italian pizza chef'), findsOneWidget);
  });
}
