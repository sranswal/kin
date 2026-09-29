import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kin/app.dart';
import 'package:kin/core/services/preferences_service.dart';
import 'package:kin/features/about/about_page.dart';
import 'package:kin/features/onboarding/onboarding_page.dart';
import 'package:kin/features/settings/settings_page.dart';

void main() {
  setUp(() {
    PreferencesService.mockOnboardingCompleted = null;
  });

  tearDown(() {
    PreferencesService.mockOnboardingCompleted = null;
  });

  group('M7 First-Launch Onboarding & Persistence', () {
    testWidgets('KinApp displays OnboardingPage when onboarding is not completed',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const KinApp(initialOnboardingCompleted: false),
      );
      await tester.pumpAndSettle();

      expect(find.text('Imagine Anyone'), findsOneWidget);
      expect(find.text('Voice-First Creation'), findsNothing);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    });

    testWidgets('OnboardingPage step progression and completion', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingPage(isInitialLaunch: true),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1
      expect(find.text('Imagine Anyone'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Step 2
      expect(find.text('Voice-First Creation'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Step 3
      expect(find.text('Real Calls & True Memory'), findsOneWidget);
      expect(find.text('Create Your First KIN'), findsOneWidget);

      // Finish Onboarding
      await tester.tap(find.text('Create Your First KIN'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(await PreferencesService.isOnboardingCompleted(), isTrue);
    });

    testWidgets('Skip button marks onboarding as completed', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: OnboardingPage(isInitialLaunch: true),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(await PreferencesService.isOnboardingCompleted(), isTrue);
    });
  });

  group('M7 About KIN Screen', () {
    testWidgets('renders brand story, philosophy, and architectural pillars',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: AboutKinPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('People aren\'t prompts.'), findsOneWidget);
      expect(find.text('The KIN Philosophy'), findsOneWidget);
      expect(find.text('Persistent Memory & Boundaries'), findsOneWidget);
      expect(find.text('5-Dimensional Relationships'), findsOneWidget);
      expect(find.text('Emotional Runtime & Avatar Reactions'), findsOneWidget);
      expect(find.text('Natural Multilingual Voice'), findsOneWidget);
      expect(find.text('KIN v1.0.0 (Build 1)'), findsOneWidget);
    });
  });

  group('M7 Settings Screen', () {
    testWidgets('renders voice permissions, sounds, bin shortcut, and onboarding replay',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(home: SettingsPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Microphone Access'), findsOneWidget);
      expect(find.text('Call Sound Effects'), findsOneWidget);
      expect(find.text('Archived KINs (Bin)'), findsOneWidget);
      expect(find.text('Replay Onboarding Guide'), findsOneWidget);
      expect(find.text('About KIN'), findsOneWidget);
    });
  });

  group('M7 Multi-Viewport Responsive Tests (Zero RenderFlex Overflow)', () {
    const viewports = [
      Size(320, 640), // Small / Compact Android
      Size(360, 800), // Standard Android
      Size(390, 844), // iPhone 12/13/14
      Size(412, 915), // Pixel 7/8 / Modern large phone
    ];

    for (final size in viewports) {
      testWidgets('AboutKinPage renders cleanly on ${size.width}x${size.height}',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const MaterialApp(home: AboutKinPage()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });

      testWidgets('SettingsPage renders cleanly on ${size.width}x${size.height}',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const MaterialApp(home: SettingsPage()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });

      testWidgets('OnboardingPage renders cleanly on ${size.width}x${size.height}',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const MaterialApp(home: OnboardingPage(isInitialLaunch: true)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  });
}
