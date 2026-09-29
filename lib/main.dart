import 'package:flutter/material.dart';
import 'core/services/preferences_service.dart';
import 'core/theme/kin_brand.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  KinBrand.init();
  final onboardingCompleted = await PreferencesService.isOnboardingCompleted();
  runApp(KinApp(initialOnboardingCompleted: onboardingCompleted));
}