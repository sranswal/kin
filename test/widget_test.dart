import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:kin/app.dart';

import 'package:kin/core/theme/kin_brand.dart';

void main() {
  testWidgets('KinApp smoke test renders home page', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const KinApp());

    expect(find.byType(KinWordmark), findsOneWidget);
    expect(find.text('Create someone.'), findsOneWidget);
    expect(find.text('Create a KIN'), findsOneWidget);
  });
}
