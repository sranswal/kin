import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/kin_brand.dart';
import '../character/character_api.dart';
import '../character/character_creation_api.dart';
import 'audio_recorder_service.dart';
import 'character_preview_page.dart';

class CharacterCreationPage extends StatefulWidget {
  const CharacterCreationPage({super.key});

  @override
  State<CharacterCreationPage> createState() => _CharacterCreationPageState();
}

class _CharacterCreationPageState extends State<CharacterCreationPage>
    with SingleTickerProviderStateMixin {
  final AudioRecorderService _recorderService = AudioRecorderService();
  final CharacterCreationApi _creationApi = CharacterCreationApi();
  final TextEditingController _textController = TextEditingController();
  late final AnimationController _breathController;

  bool _isRecording = false;
  bool _isProcessing = false;
  bool _showTextFallback = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (!kIsWeb &&
        !Platform.environment.containsKey('FLUTTER_TEST') &&
        !WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      _breathController.repeat(reverse: true);
    }
    _resetState();
  }

  void _resetState() {
    _textController.clear();
    _isRecording = false;
    _isProcessing = false;
    _showTextFallback = false;
    _errorMessage = null;
  }

  @override
  void dispose() {
    _breathController.dispose();
    _recorderService.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _toggleVoice() async {
    if (_isProcessing) return;

    if (!_isRecording) {
      setState(() {
        _errorMessage = null;
      });

      final path = await _recorderService.start();
      if (!mounted) return;

      if (path == null) {
        setState(() {
          _errorMessage = 'Microphone permission or audio device unavailable.';
        });
        return;
      }

      setState(() {
        _isRecording = true;
      });
    } else {
      setState(() {
        _isRecording = false;
        _isProcessing = true;
      });

      try {
        final filePath = await _recorderService.stop();
        if (filePath == null || filePath.isEmpty) {
          throw Exception('No audio captured.');
        }

        // 1. Transcribe audio via SpeechProvider
        final transcript = await _creationApi.transcribeAudio(filePath);
        if (transcript.isEmpty) {
          throw Exception("Didn't catch that. Please try speaking again.");
        }

        // 2. Extract structured character from transcript via CreatorAgent
        final character = await _creationApi.extractCharacter(transcript);

        // 3. Persist character immediately to library
        try {
          await CharacterApi().saveCharacter(character);
        } catch (e) {
          debugPrint('Error saving created character to library: $e');
        }

        if (!mounted) return;

        _resetState();

        // 4. Navigate to preview (replacing creation page in stack)
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => CharacterPreviewPage(character: character),
          ),
        );
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _isProcessing = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  Future<void> _submitTextFallback() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isProcessing) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final character = await _creationApi.extractCharacter(text);

      // Persist character immediately to library
      try {
        await CharacterApi().saveCharacter(character);
      } catch (e) {
        debugPrint('Error saving created character to library: $e');
      }

      if (!mounted) return;

      _resetState();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CharacterPreviewPage(character: character),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: !_isProcessing,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) {
            _recorderService.cancel();
          }
        },
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                backgroundColor: KinBrand.bgDark,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white70,
                  ),
                  onPressed: () {
                    _recorderService.cancel();
                    Navigator.of(context).pop();
                  },
                ),
                title: const KinWordmark(symbolSize: 26, fontSize: 18),
                centerTitle: false,
              ),

              // Everything below this scrolls
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      child: Column(
                        children: [
                          // Main heading
                          const Text(
                            'Create your KIN.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -1.5,
                            ),
                          ),

                          const Text(
                            'Tell me who you want to meet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.white54,
                            ),
                          ),

                          const SizedBox(height: 36),

                          // Voice interaction button with breathing animation
                          AnimatedBuilder(
                            animation: _breathController,
                            builder: (context, child) {
                              final scale = _isRecording
                                  ? 1.0 + (_breathController.value * 0.08)
                                  : 1.0 + (_breathController.value * 0.035);
                              final glowAlpha = _isRecording
                                  ? 0.45 + (_breathController.value * 0.25)
                                  : 0.25 + (_breathController.value * 0.15);

                              return Transform.scale(
                                scale: scale,
                                child: GestureDetector(
                                  onTap: _toggleVoice,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    width: 150,
                                    height: 150,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: _isRecording
                                          ? null
                                          : _isProcessing
                                          ? null
                                          : KinBrand.primaryGradient,
                                      color: _isRecording
                                          ? const Color(0xFFEF4444)
                                          : _isProcessing
                                          ? KinBrand.cardDark
                                          : null,
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: _isRecording
                                              ? 0.9
                                              : _isProcessing
                                              ? 0.5
                                              : 0.35,
                                        ),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color:
                                              (_isRecording
                                                      ? const Color(0xFFEF4444)
                                                      : KinBrand.coral)
                                                  .withValues(alpha: glowAlpha),
                                          blurRadius: _isRecording ? 45 : 30,
                                          spreadRadius: _isRecording ? 8 : 4,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: _isProcessing
                                          ? const SizedBox(
                                              width: 42,
                                              height: 42,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Icon(
                                              _isRecording
                                                  ? Icons.stop_rounded
                                                  : Icons.mic_none_rounded,
                                              size: 48,
                                              color: Colors.white,
                                            ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 28),

                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              _isProcessing
                                  ? 'Creating your KIN...'
                                  : _isRecording
                                  ? 'Listening... Tap to finish'
                                  : 'Tap to start talking',
                              key: ValueKey('$_isRecording-$_isProcessing'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: _isRecording
                                    ? Colors.white
                                    : Colors.white70,
                              ),
                            ),
                          ),

                          if (_errorMessage != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.redAccent.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 18),

                          const SizedBox(
                            width: 500,
                            child: Text(
                              'Describe them however you want. '
                              'Their personality, story, voice, habits, secrets... '
                              'I’ll figure out the rest.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.6,
                                color: Colors.white30,
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children:
                                [
                                      'Who are they?',
                                      'What\'s their story?',
                                      'What are they like?',
                                      'What do they love?',
                                      'What should they never do?',
                                    ]
                                    .map(
                                      (prompt) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: KinBrand.secondarySurface,
                                          borderRadius: BorderRadius.circular(
                                            100,
                                          ),
                                          border: Border.all(
                                            color: KinBrand.borderSubtle,
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Text(
                                          prompt,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.white70,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                          ),

                          const SizedBox(height: 36),

                          // Text fallback toggle
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _showTextFallback = !_showTextFallback;
                              });
                            },
                            icon: Icon(
                              _showTextFallback
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_alt_outlined,
                              color: Colors.white38,
                              size: 18,
                            ),
                            label: Text(
                              _showTextFallback
                                  ? 'Hide text input'
                                  : 'Or describe with text',
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 13,
                              ),
                            ),
                          ),

                          if (_showTextFallback) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: KinBrand.cardDark,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: KinBrand.border),
                              ),
                              child: Column(
                                children: [
                                  TextField(
                                    controller: _textController,
                                    maxLines: 3,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      hintText:
                                          'E.g. "I want an eccentric French baker named Pierre who loves making croissants..."',
                                      hintStyle: TextStyle(
                                        color: Colors.white24,
                                      ),
                                      border: InputBorder.none,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: KinPrimaryButton(
                                      label: 'Create',
                                      height: 42,
                                      borderRadius: 12,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                      ),
                                      isLoading: _isProcessing,
                                      onPressed: _isProcessing
                                          ? null
                                          : _submitTextFallback,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 32),

                          // Example prompt
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: KinBrand.cardDark,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: KinBrand.border),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Try saying',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white30,
                                  ),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  '“I want a cheerful French chef named Pierre. '
                                  'He takes pastry baking very seriously, loves telling funny kitchen stories, '
                                  'and speaks with warmth.”',
                                  style: TextStyle(
                                    fontSize: 15,
                                    height: 1.5,
                                    color: Colors.white60,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
