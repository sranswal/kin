import 'package:flutter/material.dart';

import '../../core/theme/kin_brand.dart';
import '../../models/kin_character.dart';
import 'call_session_manager.dart';

class KinCallPage extends StatefulWidget {
  final KinCharacter character;
  final String? appId;

  const KinCallPage({
    super.key,
    required this.character,
    this.appId,
  });

  @override
  State<KinCallPage> createState() => _KinCallPageState();
}

class _KinCallPageState extends State<KinCallPage>
    with SingleTickerProviderStateMixin {
  final CallSessionManager _manager = CallSessionManager.instance;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    debugPrint(
      '[KIN_CALL_PAGE] initState() called for character=${widget.character.name} (${widget.character.id})',
    );
    if ((!_manager.isCallActive ||
            _manager.activeCharacter?.id != widget.character.id) &&
        _manager.status != CallStatus.ending &&
        _manager.status != CallStatus.ended) {
      _manager
          .startCall(widget.character, appIdOverride: widget.appId)
          .catchError((e) {
        debugPrint('[KIN_CALL_PAGE] startCall error: $e');
      });
    }
  }

  void _minimize() {
    if (_manager.status == CallStatus.ending || _manager.status == CallStatus.ended) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    debugPrint('[KIN_CALL_PAGE] Minimizing call for ${widget.character.name}');
    _manager.minimize();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _endCall() async {
    if (_manager.status == CallStatus.ending || _manager.status == CallStatus.ended) {
      return;
    }
    debugPrint('[KIN_CALL_PAGE] Ending call for ${widget.character.name}');
    final endFuture = _manager.endCall();
    if (mounted) {
      Navigator.of(context).pop();
    }
    await endFuture;
  }

  @override
  void dispose() {
    debugPrint('[KIN_CALL_PAGE] dispose() invoked');
    _pulseController.dispose();
    if (_manager.isCallActive &&
        !_manager.isMinimized &&
        _manager.status != CallStatus.ending &&
        _manager.status != CallStatus.ended) {
      _manager.minimize();
    }
    super.dispose();
  }

  String get _statusText {
    if (_manager.status == CallStatus.ending) {
      return 'Ending call...';
    }

    if (_manager.status == CallStatus.ended) {
      return 'Call ended';
    }

    if (_manager.errorMessage != null) {
      return 'Something went wrong';
    }

    if (_manager.status == CallStatus.connecting) {
      return 'Calling ${widget.character.name}...';
    }

    if (!_manager.isConnected) {
      return 'Connecting...';
    }

    if (!_manager.characterPresent) {
      return 'Waiting for ${widget.character.name}...';
    }

    if (_manager.characterSpeaking || _manager.conversationState == ConversationState.speaking) {
      return '${widget.character.name} is speaking';
    }

    if (_manager.conversationState == ConversationState.thinking) {
      return '${widget.character.name} is thinking...';
    }

    if (_manager.userSpeaking || _manager.conversationState == ConversationState.listening) {
      return 'Listening...';
    }

    return '${widget.character.name} is here';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _manager,
      builder: (context, _) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (_manager.status == CallStatus.ending || _manager.status == CallStatus.ended) {
              Navigator.of(context).pop();
              return;
            }
            _minimize();
          },
          child: Scaffold(
            backgroundColor: KinBrand.bgDark,
            body: SafeArea(
              child: Stack(
                children: [
                  // Background glow.
                  Positioned(
                    top: -140,
                    left: -100,
                    right: -100,
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final opacity = _manager.characterSpeaking
                            ? 0.12 + (_pulseController.value * 0.08)
                            : 0.06;

                        return Container(
                          height: 360,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: KinBrand.coral.withValues(
                                  alpha: opacity,
                                ),
                                blurRadius: 140,
                                spreadRadius: 60,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  Column(
                    children: [
                      _buildHeader(),

                      Expanded(
                        child: Center(
                          child: _buildCharacterArea(),
                        ),
                      ),

                      _buildControls(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          _GlassButton(
            icon: Icons.keyboard_arrow_down_rounded,
            onPressed: _minimize,
          ),

          const Spacer(),

          if (_manager.isConnected)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF6EE7B7),
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  _manager.formattedCallTime,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),

          const Spacer(),

          _GlassButton(
            icon: Icons.more_horiz_rounded,
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterArea() {
    final isActive = _manager.characterSpeaking || _manager.userSpeaking;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final pulse = isActive
                ? 1.0 + (_pulseController.value * 0.035)
                : 1.0;

            return Transform.scale(
              scale: pulse,
              child: _buildAvatar(isActive: isActive),
            );
          },
        ),

        const SizedBox(height: 36),

        Text(
          widget.character.name,
          style: const TextStyle(
            fontFamily: KinBrand.fontFamily,
            color: KinBrand.seashell,
            fontSize: 26,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          widget.character.role,
          style: const TextStyle(
            fontFamily: KinBrand.fontFamily,
            color: Colors.white54,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.2,
          ),
        ),

        const SizedBox(height: 18),

        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildStatusPill(),
            if (_manager.isConnected && _manager.characterPresent)
              _buildEmotionPill(),
          ],
        ),

        if (_manager.errorMessage != null) ...[
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              _manager.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFF87171),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusPill() {
    final isError = _manager.errorMessage != null;
    final isSpeaking = _manager.characterSpeaking || _manager.conversationState == ConversationState.speaking;
    final isThinking = _manager.conversationState == ConversationState.thinking;
    final isListening = _manager.userSpeaking || _manager.conversationState == ConversationState.listening;

    Color dotColor = Colors.white24;
    if (isError) {
      dotColor = const Color(0xFFEF4444);
    } else if (isSpeaking) {
      dotColor = const Color(0xFF6EE7B7);
    } else if (isThinking) {
      dotColor = const Color(0xFFFBBF24);
    } else if (isListening) {
      dotColor = const Color(0xFF60A5FA);
    } else if (_manager.characterPresent) {
      dotColor = const Color(0xFF6EE7B7);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _statusText,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionPill() {
    final visuals = _getEmotionVisuals(_manager.currentEmotion);
    final intensityPct = (_manager.emotionIntensity * 100).toInt();
    final isNeutral = _manager.currentEmotion.toLowerCase() == 'neutral';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: visuals.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: visuals.primaryColor.withValues(alpha: 0.22),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            visuals.icon,
            size: 13,
            color: visuals.primaryColor,
          ),
          const SizedBox(width: 6),
          Text(
            isNeutral ? visuals.label : '${visuals.label} • $intensityPct%',
            style: TextStyle(
              color: visuals.primaryColor.withValues(alpha: 0.9),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar({required bool isActive}) {
    final isConnecting = _manager.status == CallStatus.connecting;
    final isSpeaking = _manager.characterSpeaking || _manager.conversationState == ConversationState.speaking;
    final isThinking = _manager.conversationState == ConversationState.thinking;
    final isListening = _manager.userSpeaking || _manager.conversationState == ConversationState.listening;

    final visuals = _getEmotionVisuals(_manager.currentEmotion);
    final intensity = _manager.emotionIntensity.clamp(0.0, 1.0);
    final audioBoost = (_manager.remoteAudioLevel * 20.0);

    return SizedBox(
      width: 184,
      height: 184,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Connecting acoustic pulse wave
          if (isConnecting)
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, _) {
                final ringSize = 144 + (_pulseController.value * 38);
                return Container(
                  width: ringSize,
                  height: ringSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: KinBrand.coral.withValues(
                        alpha: 0.55 * (1.0 - _pulseController.value),
                      ),
                      width: 1.5,
                    ),
                  ),
                );
              },
            ),

          // Audio-reactive outer aura / ripple
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSpeaking
                ? 172 + audioBoost
                : isThinking
                    ? 166
                    : isListening
                        ? 168
                        : 154,
            height: isSpeaking
                ? 172 + audioBoost
                : isThinking
                    ? 166
                    : isListening
                        ? 168
                        : 154,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSpeaking
                    ? visuals.primaryColor.withValues(alpha: 0.35 + (intensity * 0.25))
                    : isThinking
                        ? const Color(0xFFFBBF24).withValues(alpha: 0.25)
                        : isListening
                            ? const Color(0xFF60A5FA).withValues(alpha: 0.25)
                            : visuals.glowColor.withValues(alpha: 0.15),
                width: isSpeaking ? 1.5 : 1,
              ),
              boxShadow: [
                if (isSpeaking || intensity > 0.5)
                  BoxShadow(
                    color: visuals.glowColor.withValues(alpha: 0.35 * intensity),
                    blurRadius: isSpeaking ? 28 + audioBoost : 18,
                    spreadRadius: isSpeaking ? 4 : 1,
                  ),
              ],
            ),
          ),

          // Mid ring
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: isSpeaking
                ? 156 + (audioBoost * 0.6)
                : isThinking
                    ? 152
                    : isListening
                        ? 152
                        : 146,
            height: isSpeaking
                ? 156 + (audioBoost * 0.6)
                : isThinking
                    ? 152
                    : isListening
                        ? 152
                        : 146,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSpeaking
                    ? visuals.primaryColor.withValues(alpha: 0.6)
                    : isThinking
                        ? const Color(0xFFFBBF24).withValues(alpha: 0.4)
                        : isListening
                            ? const Color(0xFF60A5FA).withValues(alpha: 0.4)
                            : visuals.primaryColor.withValues(alpha: 0.12),
                width: isSpeaking ? 2 : 1,
              ),
            ),
          ),

          // Avatar core surface
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: isSpeaking ? 142 : 136,
            height: isSpeaking ? 142 : 136,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(const Color(0xFF2A2A30), visuals.secondaryColor, 0.20)!,
                  const Color(0xFF111114),
                ],
              ),
              border: Border.all(
                color: visuals.primaryColor.withValues(
                  alpha: isSpeaking ? 0.45 : 0.18,
                ),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 35,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              visuals.icon,
              color: visuals.primaryColor.withValues(alpha: 0.9),
              size: 64,
            ),
          ),

          // Small online indicator
          Positioned(
            right: 26,
            bottom: 26,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: _manager.characterPresent
                    ? const Color(0xFF6EE7B7)
                    : Colors.white24,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF08080A),
                  width: 4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _CallControlButton(
            icon: _manager.micEnabled
                ? Icons.mic_rounded
                : Icons.mic_off_rounded,
            label: _manager.micEnabled ? 'Mute' : 'Unmute',
            active: !_manager.micEnabled,
            onPressed: () => _manager.toggleMic(),
          ),

          _CallControlButton(
            icon: Icons.volume_up_rounded,
            label: 'Speaker',
            onPressed: () => _manager.toggleSpeaker(),
          ),

          _CallControlButton(
            icon: Icons.call_end_rounded,
            label: 'End',
            destructive: true,
            onPressed: (_manager.status == CallStatus.ending ||
                    _manager.status == CallStatus.ended)
                ? () {}
                : _endCall,
          ),
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _GlassButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.06),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: Colors.white70,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool active;
  final bool destructive;

  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.active = false,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color foregroundColor;
    Color borderColor;

    if (destructive) {
      backgroundColor = const Color(0xFFEF4444);
      foregroundColor = Colors.white;
      borderColor = Colors.transparent;
    } else if (active) {
      backgroundColor = Colors.white.withValues(alpha: 0.18);
      foregroundColor = Colors.white;
      borderColor = Colors.white.withValues(alpha: 0.25);
    } else {
      backgroundColor = Colors.white.withValues(alpha: 0.06);
      foregroundColor = Colors.white70;
      borderColor = Colors.white.withValues(alpha: 0.08);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: backgroundColor,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: borderColor, width: 0.5),
              ),
              child: Icon(
                icon,
                color: foregroundColor,
                size: 24,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: destructive ? const Color(0xFFEF4444) : Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _EmotionVisuals {
  final Color primaryColor;
  final Color secondaryColor;
  final Color glowColor;
  final IconData icon;
  final String label;

  const _EmotionVisuals({
    required this.primaryColor,
    required this.secondaryColor,
    required this.glowColor,
    required this.icon,
    required this.label,
  });
}

_EmotionVisuals _getEmotionVisuals(String emotion) {
  switch (emotion.toLowerCase()) {
    case 'happy':
      return const _EmotionVisuals(
        primaryColor: Color(0xFFFBBF24), // warm amber
        secondaryColor: Color(0xFFD97706),
        glowColor: Color(0x66FBBF24),
        icon: Icons.sentiment_satisfied_alt_rounded,
        label: 'Happy',
      );
    case 'amused':
      return const _EmotionVisuals(
        primaryColor: Color(0xFFA855F7), // playful purple/violet
        secondaryColor: Color(0xFF7C3AED),
        glowColor: Color(0x66A855F7),
        icon: Icons.sentiment_very_satisfied_rounded,
        label: 'Amused',
      );
    case 'sad':
      return const _EmotionVisuals(
        primaryColor: Color(0xFF60A5FA), // subdued cool blue
        secondaryColor: Color(0xFF3B82F6),
        glowColor: Color(0x4460A5FA),
        icon: Icons.sentiment_dissatisfied_rounded,
        label: 'Sad',
      );
    case 'defensive':
      return const _EmotionVisuals(
        primaryColor: Color(0xFFF87171), // restrained coral / red
        secondaryColor: Color(0xFFDC2626),
        glowColor: Color(0x55F87171),
        icon: Icons.shield_outlined,
        label: 'Defensive',
      );
    case 'excited':
      return const _EmotionVisuals(
        primaryColor: Color(0xFF34D399), // vibrant emerald / cyan
        secondaryColor: Color(0xFF059669),
        glowColor: Color(0x7734D399),
        icon: Icons.auto_awesome_rounded,
        label: 'Excited',
      );
    case 'neutral':
    default:
      return const _EmotionVisuals(
        primaryColor: Color(0xFF94A3B8), // calm slate
        secondaryColor: Color(0xFF475569),
        glowColor: Color(0x2294A3B8),
        icon: Icons.face_rounded,
        label: 'Calm',
      );
  }
}