import 'package:flutter/material.dart';

import '../../core/theme/kin_brand.dart';
import '../character_creation/character_creation_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _steps = [
    {
      'title': 'Imagine Anyone',
      'subtitle': 'A sarcastic roommate, a thoughtful teacher, or an adventurous storyteller. You define who they are.',
      'badge': 'Imagine',
      'icon': 'psychology_rounded',
    },
    {
      'title': 'Voice-First Creation',
      'subtitle': 'No lengthy questionnaires. Just describe them naturally with your voice—their tone, personality, languages, and boundaries.',
      'badge': 'Create',
      'icon': 'mic_rounded',
    },
    {
      'title': 'Real Calls & True Memory',
      'subtitle': 'Speak in real-time. Your KIN remembers your life, reacts emotionally, switches languages, and evolves your relationship.',
      'badge': 'Meet & Evolve',
      'icon': 'phone_in_talk_rounded',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding({bool openCreation = false}) {
    if (openCreation) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CharacterCreationPage()),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KinBrand.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with Skip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    KinBrand.primaryLogo,
                    height: 32,
                    errorBuilder: (context, error, stackTrace) => const Text(
                      'KIN',
                      style: TextStyle(
                        fontFamily: KinBrand.fontFamily,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: KinBrand.seashell,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _finishOnboarding(openCreation: false),
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        fontFamily: KinBrand.fontFamily,
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Page View with Step Cards
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Glow Icon Container
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: KinBrand.primaryGradient,
                            boxShadow: [
                              BoxShadow(
                                color: KinBrand.coral.withValues(alpha: 0.35),
                                blurRadius: 40,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Icon(
                            index == 0
                                ? Icons.psychology_rounded
                                : index == 1
                                    ? Icons.mic_rounded
                                    : Icons.phone_in_talk_rounded,
                            color: Colors.white,
                            size: 54,
                          ),
                        ),

                        const SizedBox(height: 36),

                        // Pill Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: KinBrand.violet.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: KinBrand.violet.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            step['badge']!,
                            style: const TextStyle(
                              fontFamily: KinBrand.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: KinBrand.coralRose,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Title
                        Text(
                          step['title']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: KinBrand.fontFamily,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: KinBrand.seashell,
                            letterSpacing: -0.5,
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Subtitle
                        Text(
                          step['subtitle']!,
                          textAlign: TextAlign.center,
                          style: KinBrand.bodyMedium.copyWith(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),

                        if (index == 0) ...[
                          const SizedBox(height: 24),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              KinBrand.featuresBanner,
                              height: 38,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),

            // Indicator Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _steps.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: _currentPage == i ? KinBrand.primaryGradient : null,
                    color: _currentPage == i ? null : Colors.white24,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Bottom Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: KinPrimaryButton(
                      label: _currentPage < _steps.length - 1
                          ? 'Continue'
                          : 'Create Your First KIN',
                      height: 52,
                      borderRadius: 14,
                      onPressed: () {
                        if (_currentPage < _steps.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          _finishOnboarding(openCreation: true);
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: () => _finishOnboarding(openCreation: false),
                    child: const Text(
                      'Meet Demonstration Characters',
                      style: TextStyle(
                        fontFamily: KinBrand.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
