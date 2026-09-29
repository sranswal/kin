import 'package:flutter/material.dart';

import '../../core/services/permission_service.dart';
import '../../core/services/preferences_service.dart';
import '../../core/theme/kin_brand.dart';
import '../about/about_page.dart';
import '../character/bin_page.dart';
import '../onboarding/onboarding_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _callSoundsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KinBrand.bgDark,
      appBar: AppBar(
        backgroundColor: KinBrand.bgDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            fontFamily: KinBrand.fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: KinBrand.seashell,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('VOICE & PERMISSIONS'),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: KinBrand.coral.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.mic_rounded, color: KinBrand.coral, size: 20),
                        ),
                        title: const Text(
                          'Microphone Access',
                          style: TextStyle(
                            fontFamily: KinBrand.fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: KinBrand.seashell,
                          ),
                        ),
                        subtitle: const Text(
                          'Required for real-time voice calls & creation',
                          style: TextStyle(fontSize: 12, color: Colors.white54),
                        ),
                        trailing: ElevatedButton(
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final granted = await PermissionService.ensureMicrophonePermission(
                              context,
                              characterName: 'your KIN',
                            );
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  granted
                                      ? 'Microphone permission is enabled'
                                      : 'Microphone permission not granted',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withValues(alpha: 0.08),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(color: KinBrand.borderSubtle),
                            ),
                          ),
                          child: const Text('Check', style: TextStyle(fontSize: 13)),
                        ),
                      ),
                      const Divider(color: KinBrand.border, height: 1, indent: 16, endIndent: 16),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        secondary: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: KinBrand.fuchsia.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.volume_up_rounded, color: KinBrand.fuchsia, size: 20),
                        ),
                        title: const Text(
                          'Call Sound Effects',
                          style: TextStyle(
                            fontFamily: KinBrand.fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: KinBrand.seashell,
                          ),
                        ),
                        subtitle: const Text(
                          'Plays chime when connecting, connected, or ending',
                          style: TextStyle(fontSize: 12, color: Colors.white54),
                        ),
                        value: _callSoundsEnabled,
                        activeThumbColor: KinBrand.coral,
                        activeTrackColor: KinBrand.coral.withValues(alpha: 0.5),
                        onChanged: (val) {
                          setState(() => _callSoundsEnabled = val);
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  _buildSectionHeader('CONTENT & ARCHIVE'),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: KinBrand.violet.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.delete_outline_rounded, color: KinBrand.violet, size: 20),
                        ),
                        title: const Text(
                          'Archived KINs (Bin)',
                          style: TextStyle(
                            fontFamily: KinBrand.fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: KinBrand.seashell,
                          ),
                        ),
                        subtitle: const Text(
                          'View, restore, or permanently remove soft-deleted characters',
                          style: TextStyle(fontSize: 12, color: Colors.white54),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white38),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const KinBinPage()),
                          );
                        },
                      ),
                      const Divider(color: KinBrand.border, height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: KinBrand.coralRose.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.replay_rounded, color: KinBrand.coralRose, size: 20),
                        ),
                        title: const Text(
                          'Replay Onboarding Guide',
                          style: TextStyle(
                            fontFamily: KinBrand.fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: KinBrand.seashell,
                          ),
                        ),
                        subtitle: const Text(
                          'Review product tour and core character concepts',
                          style: TextStyle(fontSize: 12, color: Colors.white54),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white38),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const OnboardingPage(isInitialLaunch: false),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  _buildSectionHeader('ABOUT'),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: KinBrand.coral.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.info_outline_rounded, color: KinBrand.coral, size: 20),
                        ),
                        title: const Text(
                          'About KIN',
                          style: TextStyle(
                            fontFamily: KinBrand.fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: KinBrand.seashell,
                          ),
                        ),
                        subtitle: const Text(
                          'Product philosophy, design system, and architecture',
                          style: TextStyle(fontSize: 12, color: Colors.white54),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white38),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AboutKinPage()),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Reset All Preferences (Debug / Fresh start)
                  Center(
                    child: TextButton.icon(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await PreferencesService.resetAll();
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Preferences reset to default.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.restore_rounded, size: 16, color: Colors.white38),
                      label: const Text(
                        'Reset App Preferences',
                        style: TextStyle(
                          fontFamily: KinBrand.fontFamily,
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: KinBrand.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: Colors.white38,
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KinBrand.border),
      ),
      child: Material(
        color: KinBrand.primarySurface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: children,
        ),
      ),
    );
  }
}
