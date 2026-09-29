import 'package:flutter/material.dart';

import '../../core/theme/kin_brand.dart';

class AboutKinPage extends StatelessWidget {
  const AboutKinPage({super.key});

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
        title: const KinWordmark(symbolSize: 26, fontSize: 18),
        centerTitle: false,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = constraints.maxWidth - 48;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Hero Header
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: KinBrand.primaryGradient,
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(
                                0,
                                255,
                                139,
                                76,
                              ).withValues(alpha: 0.35),
                              blurRadius: 36,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/images/icon.png',
                            height: 50,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: contentWidth > 0 ? contentWidth : null,
                        child: ShaderMask(
                          shaderCallback: (bounds) =>
                              KinBrand.primaryGradient.createShader(
                                Rect.fromLTWH(
                                  0,
                                  0,
                                  bounds.width,
                                  bounds.height,
                                ),
                              ),
                          child: const Text(
                            'People aren\'t prompts.',
                            textAlign: TextAlign.center,
                            softWrap: true,
                            style: TextStyle(
                              fontFamily: KinBrand.fontFamily,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.6,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        KinBrand.tagline,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: KinBrand.fontFamily,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.65),
                        ),
                      ),
                      const SizedBox(height: 36),

                      // Mission & Philosophy Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: KinBrand.primarySurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: KinBrand.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: KinBrand.coral.withValues(
                                      alpha: 0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.auto_awesome_rounded,
                                    color: KinBrand.coral,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Flexible(
                                  child: Text(
                                    'The KIN Philosophy',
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
                            const SizedBox(height: 14),
                            Text(
                              'KIN is not an assistant or a chatbot with a face. '
                              'We believe conversational characters should possess genuine emotional stakes, '
                              'deep personal boundaries, distinct conversational habits, and memories that stay '
                              'with them across conversations.',
                              style: KinBrand.bodyMedium.copyWith(
                                color: Colors.white.withValues(alpha: 0.78),
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      const Text(
                        'What makes a KIN alive',
                        style: TextStyle(
                          fontFamily: KinBrand.fontFamily,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: KinBrand.seashell,
                          letterSpacing: -0.4,
                        ),
                      ),

                      const SizedBox(height: 14),

                      _buildPillarCard(
                        icon: Icons.psychology_rounded,
                        accentColor: KinBrand.coral,
                        title: 'Persistent Memory & Boundaries',
                        description:
                            'Instead of dumping raw chat logs into prompts, characters selectively synthesize facts, preferences, emotional milestones, and secrets.',
                      ),

                      _buildPillarCard(
                        icon: Icons.favorite_rounded,
                        accentColor: KinBrand.coralRose,
                        title: '5-Dimensional Relationships',
                        description:
                            'Every interaction influences Trust, Familiarity, Affection, Respect, and Tension. Your relationship evolves uniquely with time.',
                      ),

                      _buildPillarCard(
                        icon: Icons.mood_rounded,
                        accentColor: KinBrand.fuchsia,
                        title: 'Emotional Runtime & Avatar Reactions',
                        description:
                            'Characters experience states like amusement, defensiveness, sadness, or excitement, dynamically altering visual expressions and cadence.',
                      ),

                      _buildPillarCard(
                        icon: Icons.translate_rounded,
                        accentColor: KinBrand.violet,
                        title: 'Natural Multilingual Voice',
                        description:
                            'Speak with real low-latency audio via Gemini & Agora. Characters naturally switch languages, such as Hindi and English, without breaking character.',
                      ),

                      const SizedBox(height: 28),

                      // Architecture Note
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: KinBrand.secondarySurface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: KinBrand.borderSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Demonstration Characters',
                              style: TextStyle(
                                fontFamily: KinBrand.fontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: KinBrand.seashell,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Raj is KIN\'s flagship demonstration persona—a sarcastic, food-stealing roommate '
                              'designed to showcase voice authenticity, Hinglish slang, and emotional reactions. '
                              'Every character, including Raj, can be customized or deleted at your discretion.',
                              style: KinBrand.bodySmall.copyWith(
                                color: Colors.white60,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 36),
                      const Text(
                        'KIN v1.0.0 (Build 1)',
                        style: TextStyle(
                          fontFamily: KinBrand.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: KinBrand.seashell,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Crafted with ❤️',
                        style: TextStyle(
                          fontFamily: KinBrand.fontFamily,
                          fontSize: 11,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 14),

                      Center(
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: EdgeInsets.all(10),
                                color: Colors.white,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: contentWidth > 0
                                            ? (contentWidth > 260
                                                  ? 260
                                                  : contentWidth)
                                            : 220,
                                      ),
                                      child: Image.asset(
                                        KinBrand.primaryLogo,
                                        height: 72,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const SizedBox.shrink(),
                                      ),
                                    ),

                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: contentWidth > 0
                                            ? (contentWidth > 260
                                                  ? 260
                                                  : contentWidth)
                                            : 220,
                                      ),
                                      child: Image.asset(
                                        KinBrand.featuresBanner,
                                        height: 32,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const SizedBox.shrink(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPillarCard({
    required IconData icon,
    required Color accentColor,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: KinBrand.primarySurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KinBrand.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accentColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: KinBrand.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: KinBrand.seashell,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: KinBrand.bodySmall.copyWith(
                    color: Colors.white60,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
