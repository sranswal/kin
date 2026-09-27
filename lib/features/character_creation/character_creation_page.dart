import 'package:flutter/material.dart';

import '../character/character_api.dart';
import '../character/character_creation_api.dart';
import 'audio_recorder_service.dart';
import 'character_preview_page.dart';

class CharacterCreationPage extends StatefulWidget {
  const CharacterCreationPage({super.key});

  @override
  State<CharacterCreationPage> createState() => _CharacterCreationPageState();
}

class _CharacterCreationPageState extends State<CharacterCreationPage> {
  final AudioRecorderService _recorderService = AudioRecorderService();
  final CharacterCreationApi _creationApi = CharacterCreationApi();
  final TextEditingController _textController = TextEditingController();

  bool _isRecording = false;
  bool _isProcessing = false;
  bool _showTextFallback = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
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
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
                child: Column(
                  children: [
                    // Top bar
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            _recorderService.cancel();
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                      const Spacer(),
                      const Text(
                        'KIN',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),

                  const SizedBox(height: 48),

                  // Main heading
                  const Text(
                    'Create your KIN.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1.5,
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Tell me who you want to meet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, color: Colors.white54),
                  ),

                  const SizedBox(height: 48),

                  // Voice interaction button
                  GestureDetector(
                    onTap: _toggleVoice,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isRecording
                            ? Colors.redAccent
                            : _isProcessing
                                ? const Color(0xFF1F1F24)
                                : const Color(0xFF151517),
                        border: Border.all(
                          color: Colors.white.withValues(
                            alpha: _isRecording
                                ? 0.9
                                : _isProcessing
                                    ? 0.5
                                    : 0.1,
                          ),
                          width: 1.5,
                        ),
                        boxShadow: _isRecording
                            ? [
                                BoxShadow(
                                  color: Colors.redAccent.withValues(alpha: 0.35),
                                  blurRadius: 40,
                                  spreadRadius: 8,
                                ),
                              ]
                            : null,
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
                        color: _isRecording ? Colors.white : Colors.white70,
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
                          color: Colors.redAccent.withValues(alpha: 0.3),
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
                        color: const Color(0xFF111113),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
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
                              hintStyle: TextStyle(color: Colors.white24),
                              border: InputBorder.none,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              onPressed: _isProcessing ? null : _submitTextFallback,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Create'),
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
                      color: const Color(0xFF111113),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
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
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
}
