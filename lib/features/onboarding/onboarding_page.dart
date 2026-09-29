import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/services/preferences_service.dart';
import '../../core/theme/kin_brand.dart';
import '../character_creation/character_creation_page.dart';

class OnboardingPage extends StatefulWidget {
  final bool isInitialLaunch;

  const OnboardingPage({
    super.key,
    this.isInitialLaunch = false,
  });

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _steps = [
    {
      'title': 'Imagine Anyone',
      'subtitle':
          'A sarcastic roommate, a thoughtful mentor, or an adventurous storyteller. You define their soul and boundaries.',
      'badge': 'Imagine',
    },
    {
      'title': 'Voice-First Creation',
      'subtitle':
          'No rigid forms or generic bots. Describe who they are naturally using your voice—their accent, habits, and secrets.',
      'badge': 'Create',
    },
    {
      'title': 'Real Calls & True Memory',
      'subtitle':
          'Have real-time voice calls. Your KIN remembers your shared history, reacts with genuine emotion, and evolves over time.',
      'badge': 'Meet & Evolve',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding({bool openCreation = false}) async {
    await PreferencesService.setOnboardingCompleted(true);
    if (!mounted) return;

    if (openCreation) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const CharacterCreationPage(),
        ),
      );
    } else {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const KinHomePage(),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KinBrand.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with KinWordmark and Skip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const KinWordmark(
                    symbolSize: 26,
                    fontSize: 20,
                  ),
                  TextButton(
                    onPressed: () => _finishOnboarding(openCreation: false),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      minimumSize: const Size(44, 44),
                    ),
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        fontFamily: KinBrand.fontFamily,
                        color: Colors.white.withValues(alpha: 0.6),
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
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),

                        // Glow Icon Container
                        Container(
                          width: 104,
                          height: 104,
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
                            size: 48,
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
                              letterSpacing: 0.6,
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
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Text(
                            step['subtitle']!,
                            textAlign: TextAlign.center,
                            style: KinBrand.bodyMedium.copyWith(
                              color: Colors.white.withValues(alpha: 0.68),
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                        ),

                        if (index == 0) ...[
                          const SizedBox(height: 28),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              KinBrand.featuresBanner,
                              height: 44,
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

            const SizedBox(height: 28),

            // Bottom Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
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
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                      ),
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
            ),
          ],
        ),
      ),
    );
  }
}
