import 'package:flutter/material.dart';
import 'core/theme/kin_brand.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  KinBrand.init();
  runApp(const KinApp());
}