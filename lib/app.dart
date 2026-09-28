import 'package:flutter/material.dart';
import 'features/call/call_session_manager.dart';
import 'features/call/minimized_call_banner.dart';
import 'features/character/bin_page.dart';
import 'features/character/character_api.dart';
import 'features/character_creation/character_creation_page.dart';
import 'features/character_creation/character_preview_page.dart';
import 'models/kin_character.dart';

class KinApp extends StatelessWidget {
  const KinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KIN',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF09090B),
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          surface: Color(0xFF111113),
        ),
        fontFamily: 'Arial',
      ),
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
      home: const KinHomePage(),
    );
  }
}

class KinHomePage extends StatefulWidget {
  const KinHomePage({super.key});

  @override
  State<KinHomePage> createState() => _KinHomePageState();
}

class _KinHomePageState extends State<KinHomePage> {
  final CharacterApi _characterApi = CharacterApi();
  List<KinCharacter> _characters = [];
  int _binCount = 0;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCharacters();
  }

  Future<void> _loadCharacters() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _characterApi.listCharacters(),
        _characterApi.listBin(),
      ]);
      if (!mounted) return;
      setState(() {
        _characters = results[0];
        _binCount = results[1].length;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _openCharacterCreation(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CharacterCreationPage(),
      ),
    );
    if (!mounted) return;
    _loadCharacters();
  }

  Future<void> _openCharacterPreview(
    BuildContext context,
    KinCharacter character,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CharacterPreviewPage(character: character),
      ),
    );
    if (!mounted) return;
    _loadCharacters();
  }

  Future<void> _openBin(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const KinBinPage(),
      ),
    );
    if (!mounted) return;
    _loadCharacters();
  }

  Future<void> _startCall(
    BuildContext context,
    KinCharacter character,
  ) async {
    await CallSessionManager.instance.initiateCall(context, character);
    if (!mounted) return;
    _loadCharacters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
                vertical: 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'KIN',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => _openBin(context),
                            tooltip: 'Bin ($_binCount)',
                            icon: Badge(
                              isLabelVisible: _binCount > 0,
                              label: Text('$_binCount'),
                              backgroundColor: const Color(0xFFEF4444),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white54,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: _loadCharacters,
                            tooltip: 'Refresh',
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 60),

                  const Text(
                    'Create someone.',
                    style: TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -2,
                    ),
                  ),

                  const Text(
                    'Then actually talk to them.',
                    style: TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -2,
                      color: Colors.white38,
                    ),
                  ),

                  const SizedBox(height: 24),

                  const SizedBox(
                    width: 600,
                    child: Text(
                      'Create AI characters with their own personality, '
                      'memories, emotions, voice and story.',
                      style: TextStyle(
                        fontSize: 18,
                        height: 1.5,
                        color: Colors.white54,
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),

                  SizedBox(
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: () => _openCharacterCreation(context),
                      icon: const Icon(Icons.mic_none_rounded),
                      label: const Text(
                        'Create a KIN',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 48),

                  _buildCharactersSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCharactersSection() {
    if (_loading && _characters.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: CircularProgressIndicator(color: Colors.white24),
        ),
      );
    }

    if (_characters.isEmpty) {
      if (_error != null) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1416),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.redAccent.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                color: Colors.redAccent,
                size: 24,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Could not load characters: $_error',
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF111113),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.auto_awesome_outlined,
              color: Colors.white38,
              size: 28,
            ),
            SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your KINs will live here.',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Create your first character and start a conversation.',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Your Characters',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
              ),
            ),
            if (_binCount > 0)
              TextButton.icon(
                onPressed: () => _openBin(context),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 16,
                  color: Colors.white38,
                ),
                label: Text(
                  'Bin ($_binCount)',
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        ..._characters.map((character) => _buildCharacterCard(character)),
      ],
    );
  }

  Widget _buildCharacterCard(KinCharacter character) {
    return AnimatedBuilder(
      animation: CallSessionManager.instance,
      builder: (context, _) {
        final isOnCall = CallSessionManager.instance.isCharacterOnCall(character.id);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF111113),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isOnCall
                  ? const Color(0xFF4CAF50).withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.06),
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 10,
            ),
            leading: Stack(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF222226),
                  radius: 24,
                  child: Text(
                    character.name.isNotEmpty ? character.name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isOnCall)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF111113),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            title: Row(
              children: [
                Text(
                  character.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                if (isOnCall) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Text(
                      'On Call',
                      style: TextStyle(
                        color: Color(0xFF4CAF50),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                [
                  character.role,
                  if (character.personality.traits.isNotEmpty)
                    character.personality.traits.take(3).join(', '),
                ].where((s) => s.isNotEmpty).join(' · '),
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 13,
                ),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.info_outline_rounded,
                    color: Colors.white54,
                  ),
                  tooltip: 'View Profile',
                  onPressed: () => _openCharacterPreview(context, character),
                ),
                IconButton(
                  icon: Icon(
                    isOnCall
                        ? Icons.phone_in_talk_rounded
                        : Icons.call_rounded,
                    color: isOnCall ? const Color(0xFF4CAF50) : Colors.white,
                  ),
                  tooltip: isOnCall
                      ? 'Return to Call with ${character.name}'
                      : 'Call ${character.name}',
                  onPressed: () => _startCall(context, character),
                ),
              ],
            ),
            onTap: () => _openCharacterPreview(context, character),
          ),
        );
      },
    );
  }
}