import 'package:flutter/material.dart';
import 'core/theme/kin_brand.dart';
import 'features/call/call_session_manager.dart';
import 'features/call/minimized_call_banner.dart';
import 'features/character/bin_page.dart';
import 'features/character/character_api.dart';
import 'features/character_creation/character_creation_page.dart';
import 'features/character_creation/character_preview_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'models/kin_character.dart';

class KinApp extends StatelessWidget {
  const KinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KIN',
      theme: KinBrand.lightThemeData,
      darkTheme: KinBrand.darkThemeData,
      themeMode: ThemeMode.dark,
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
                  // App Bar / Top Navigation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const KinWordmark(
                        symbolSize: 32,
                        fontSize: 24,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const OnboardingPage(),
                              ),
                            ),
                            tooltip: 'How it works',
                            icon: const Icon(
                              Icons.help_outline_rounded,
                              color: Colors.white70,
                              size: 22,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _openBin(context),
                            tooltip: 'Bin ($_binCount)',
                            icon: Badge(
                              isLabelVisible: _binCount > 0,
                              label: Text('$_binCount'),
                              backgroundColor: const Color(0xFFEF4444),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: _loadCharacters,
                            tooltip: 'Refresh',
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 52),

                  // Hero Tagline
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        KinBrand.primaryGradient.createShader(
                      Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                    ),
                    child: const Text(
                      'Create someone.',
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -2,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const Text(
                    'Bring them to life.',
                    style: TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -2,
                      color: KinBrand.seashell,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const SizedBox(
                    width: 620,
                    child: Text(
                      'Create persistent AI characters with distinct personalities, '
                      'memories, emotions, and voices. Then speak with them in real-time.',
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.5,
                        color: Colors.white60,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  KinPrimaryButton(
                    label: 'Create a KIN',
                    icon: Icons.mic_none_rounded,
                    onPressed: () => _openCharacterCreation(context),
                  ),

                  const SizedBox(height: 52),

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
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: CircularProgressIndicator(color: KinBrand.coral),
        ),
      );
    }

    if (_characters.isEmpty) {
      if (_error != null) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1416),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.redAccent.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                color: Colors.redAccent,
                size: 26,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Could not load characters: $_error',
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 14,
                  ),
                ),
              ),
              TextButton(
                onPressed: _loadCharacters,
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      return _buildEmptyState();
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
                fontSize: 22,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
                color: KinBrand.seashell,
              ),
            ),
            if (_binCount > 0)
              TextButton.icon(
                onPressed: () => _openBin(context),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 16,
                  color: Colors.white54,
                ),
                label: Text(
                  'Bin ($_binCount)',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        ..._characters.map((character) => _buildCharacterCard(character)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(36),
      decoration: BoxDecoration(
        color: KinBrand.cardDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: KinBrand.border),
      ),
      child: Column(
        children: [
          KinBrand.featuresBannerWidget(height: 160),
          const SizedBox(height: 24),
          const Text(
            'Your KINs will live here',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: KinBrand.seashell,
            ),
          ),
          const SizedBox(height: 8),
          const SizedBox(
            width: 440,
            child: Text(
              'Create your first character by describing their persona, voice, and memories.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          KinPrimaryButton(
            label: 'Create your first KIN',
            icon: Icons.add_rounded,
            onPressed: () => _openCharacterCreation(context),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterCard(KinCharacter character) {
    return AnimatedBuilder(
      animation: CallSessionManager.instance,
      builder: (context, _) {
        final isOnCall =
            CallSessionManager.instance.isCharacterOnCall(character.id);

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: KinBrand.primarySurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isOnCall
                  ? const Color(0xFF10B981)
                  : KinBrand.border,
              width: isOnCall ? 1.5 : 1.0,
            ),
            boxShadow: [
              if (isOnCall)
                BoxShadow(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _openCharacterPreview(context, character),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    // Avatar / Identity visual
                    Stack(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: isOnCall
                                ? const LinearGradient(
                                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                                  )
                                : KinBrand.primaryGradient,
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF181820),
                            ),
                            child: Center(
                              child: Text(
                                character.name.isNotEmpty
                                    ? character.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: KinBrand.seashell,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (isOnCall)
                          Positioned(
                            right: 1,
                            bottom: 1,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: KinBrand.primarySurface,
                                  width: 2.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(width: 16),

                    // Information Column
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  character.name,
                                  style: const TextStyle(
                                    color: KinBrand.seashell,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 17,
                                    letterSpacing: -0.3,
                                  ),
                                  overflow: TextOverflow.ellipsis,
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
                                    color: const Color(0xFF10B981).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(100),
                                    border: Border.all(
                                      color: const Color(0xFF10B981).withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF10B981),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Text(
                                        'On Call',
                                        style: TextStyle(
                                          color: Color(0xFF10B981),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            [
                              character.role,
                              if (character.personality.traits.isNotEmpty)
                                character.personality.traits.take(3).join(' · '),
                            ].where((s) => s.isNotEmpty).join(' • '),
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Actions: Studio info + Talk CTA
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.info_outline_rounded,
                            color: Colors.white54,
                            size: 20,
                          ),
                          tooltip: 'Character Studio',
                          onPressed: () => _openCharacterPreview(context, character),
                        ),
                        const SizedBox(width: 4),
                        ElevatedButton(
                          onPressed: () => _startCall(context, character),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isOnCall
                                ? const Color(0xFF059669)
                                : Colors.white.withValues(alpha: 0.08),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isOnCall
                                    ? const Color(0xFF10B981).withValues(alpha: 0.5)
                                    : Colors.white.withValues(alpha: 0.12),
                                width: 0.8,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isOnCall
                                    ? Icons.phone_in_talk_rounded
                                    : Icons.call_rounded,
                                size: 15,
                                color: isOnCall ? Colors.white : KinBrand.coral,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isOnCall ? 'Return' : 'Talk',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}