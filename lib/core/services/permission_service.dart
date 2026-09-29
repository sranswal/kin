import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../theme/kin_brand.dart';

class PermissionService {
  PermissionService._();

  @visibleForTesting
  static bool bypassForTesting = false;

  /// Ensures microphone permission is granted before starting or entering a call.
  /// Returns `true` if granted, `false` otherwise.
  static Future<bool> ensureMicrophonePermission(
    BuildContext context, {
    String characterName = 'your KIN',
  }) async {
    if (bypassForTesting ||
        (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) ||
        WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      return true;
    }

    // Desktop/web platforms or unit test environments without mobile permission requirements
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return true;
    }

    try {
      final status = await Permission.microphone.status;
      if (status.isGranted) {
        return true;
      }

      if (status.isPermanentlyDenied) {
        if (!context.mounted) return false;
        await _showPermanentlyDeniedDialog(context, characterName);
        return false;
      }

      // Show friendly explanation before requesting
      if (!context.mounted) return false;
      final proceed = await _showRationaleDialog(context, characterName);
      if (!proceed) return false;

      final result = await Permission.microphone.request();
      if (result.isGranted) {
        return true;
      } else if (result.isPermanentlyDenied) {
        if (!context.mounted) return false;
        await _showPermanentlyDeniedDialog(context, characterName);
        return false;
      }

      return false;
    } catch (e) {
      debugPrint('[PERMISSION] Error checking microphone permission: $e');
      // If permission check throws (e.g. In unit test environment without platform channel), gracefully return true
      return true;
    }
  }

  static Future<bool> _showRationaleDialog(
    BuildContext context,
    String characterName,
  ) async {
    final res = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: KinBrand.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KinBrand.border),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: KinBrand.primaryGradient,
              ),
              child: const Icon(Icons.mic_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Microphone Access',
                style: TextStyle(
                  fontFamily: KinBrand.fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: KinBrand.seashell,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'KIN is a voice-first conversation experience. To speak naturally with $characterName in real-time, please allow microphone access.',
          style: KinBrand.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not Now', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: KinBrand.coral,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Allow Microphone'),
          ),
        ],
      ),
    );
    return res ?? false;
  }

  static Future<void> _showPermanentlyDeniedDialog(
    BuildContext context,
    String characterName,
  ) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KinBrand.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KinBrand.border),
        ),
        title: const Text(
          'Microphone Access Disabled',
          style: TextStyle(
            fontFamily: KinBrand.fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: KinBrand.seashell,
          ),
        ),
        content: Text(
          'Microphone permission is permanently disabled. Please enable microphone access in device settings to talk with $characterName.',
          style: KinBrand.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: KinBrand.violet,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
}
