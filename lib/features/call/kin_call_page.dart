import 'package:flutter/material.dart';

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

    if (_manager.characterSpeaking) {
      return '${widget.character.name} is speaking';
    }

    if (_manager.userSpeaking) {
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
            backgroundColor: const Color(0xFF08080A),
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
                            ? 0.10 + (_pulseController.value * 0.08)
                            : 0.05;

                        return Container(
                          height: 360,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(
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
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          widget.character.role,
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.2,
          ),
        ),

        const SizedBox(height: 18),

        _buildStatusPill(),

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
    final isSpeaking = _manager.characterSpeaking;
    final isListening = _manager.userSpeaking;

    Color dotColor = Colors.white24;
    if (isError) {
      dotColor = const Color(0xFFEF4444);
    } else if (isSpeaking) {
      dotColor = const Color(0xFF6EE7B7);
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

  Widget _buildAvatar({required bool isActive}) {
    final isSpeaking = _manager.characterSpeaking;
    final isListening = _manager.userSpeaking;

    return SizedBox(
      width: 172,
      height: 172,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer halo ring.
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: isSpeaking
                ? 172
                : isListening
                    ? 168
                    : 154,
            height: isSpeaking
                ? 172
                : isListening
                    ? 168
                    : 154,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSpeaking
                    ? Colors.white.withValues(alpha: 0.16)
                    : isListening
                        ? Colors.white.withValues(alpha: 0.10)
                        : Colors.transparent,
                width: 1,
              ),
            ),
          ),

          // Mid ring.
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: isSpeaking
                ? 156
                : isListening
                    ? 152
                    : 146,
            height: isSpeaking
                ? 156
                : isListening
                    ? 152
                    : 146,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSpeaking
                    ? Colors.white.withValues(alpha: 0.45)
                    : isListening
                        ? Colors.white.withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.08),
                width: isSpeaking ? 2 : 1,
              ),
            ),
          ),

          // Avatar surface.
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: isSpeaking ? 142 : 136,
            height: isSpeaking ? 142 : 136,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2A2A30),
                  Color(0xFF111114),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(
                  alpha: isSpeaking ? 0.22 : 0.10,
                ),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 35,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white70,
              size: 68,
            ),
          ),

          // Small online indicator.
          Positioned(
            right: 22,
            bottom: 22,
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