import 'package:flutter/material.dart';
import '../call/call_session_manager.dart';
import '../character/character_api.dart';
import '../../models/kin_character.dart';

class CharacterPreviewPage extends StatefulWidget {
  final KinCharacter character;

  const CharacterPreviewPage({
    super.key,
    required this.character,
  });

  @override
  State<CharacterPreviewPage> createState() => _CharacterPreviewPageState();
}

class _CharacterPreviewPageState extends State<CharacterPreviewPage> {
  late KinCharacter _character;
  Future<Map<String, dynamic>?>? _relationshipFuture;

  @override
  void initState() {
    super.initState();
    _character = widget.character;
    _fetchRelationship();
  }

  void _fetchRelationship() {
    setState(() {
      _relationshipFuture = CharacterApi().getRelationship(_character.id);
    });
  }

  Future<void> _handleDeleteCharacter() async {
    final canDelete = await CallSessionManager.instance.checkCanDelete(
      context,
      _character,
    );
    if (!canDelete || !mounted) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16161A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: Text(
          'Move ${_character.name} to Bin?',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          "${_character.name}'s memories, relationship history and character configuration will be kept so the character can be restored.",
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Move to Bin'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await CharacterApi().deleteCharacter(_character.id);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_character.name} moved to Bin'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete character: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _openEditDialog() {
    final roleController = TextEditingController(text: _character.role);
    final traitsController = TextEditingController(
      text: _character.personality.traits.join(', '),
    );
    final backstoryController = TextEditingController(
      text: _character.story.backstory,
    );
    final likesController = TextEditingController(
      text: _character.behavior.likes.join(', '),
    );
    final dislikesController = TextEditingController(
      text: _character.behavior.dislikes.join(', '),
    );
    final boundariesController = TextEditingController(
      text: _character.behavior.boundaries.join(', '),
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141416),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Edit ${_character.name}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Adjust persona details, knowledge boundaries, and traits.',
                  style: TextStyle(fontSize: 13, color: Colors.white38),
                ),
                const SizedBox(height: 20),
                _EditTextField(
                  label: 'Profession / Role (Sets Knowledge Boundaries)',
                  controller: roleController,
                  hintText: 'e.g. Neighborhood Barber, Software Engineer',
                ),
                const SizedBox(height: 14),
                _EditTextField(
                  label: 'Personality Traits (comma-separated)',
                  controller: traitsController,
                  hintText: 'e.g. sarcastic, confident, loyal',
                ),
                const SizedBox(height: 14),
                _EditTextField(
                  label: 'Backstory & Life Experience',
                  controller: backstoryController,
                  maxLines: 3,
                  hintText: 'Describe their background, daily life, and history.',
                ),
                const SizedBox(height: 14),
                _EditTextField(
                  label: 'Likes (comma-separated)',
                  controller: likesController,
                  hintText: 'e.g. spicy food, cooking, debate',
                ),
                const SizedBox(height: 14),
                _EditTextField(
                  label: 'Dislikes (comma-separated)',
                  controller: dislikesController,
                  hintText: 'e.g. admitting defeat, unsolicited advice',
                ),
                const SizedBox(height: 14),
                _EditTextField(
                  label: 'Behavioral Boundaries (comma-separated)',
                  controller: boundariesController,
                  hintText: 'e.g. keep teasing friendly, never truly insult',
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () async {
                      final updatedTraits = traitsController.text
                          .split(',')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toList();

                      final updatedLikes = likesController.text
                          .split(',')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toList();

                      final updatedDislikes = dislikesController.text
                          .split(',')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toList();

                      final updatedBoundaries = boundariesController.text
                          .split(',')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toList();

                      final updatedCharacter = KinCharacter(
                        id: _character.id,
                        name: _character.name,
                        age: _character.age,
                        role: roleController.text.trim().isNotEmpty
                            ? roleController.text.trim()
                            : _character.role,
                        appearance: _character.appearance,
                        personality: Personality(
                          traits: updatedTraits.isNotEmpty
                              ? updatedTraits
                              : _character.personality.traits,
                          humor: _character.personality.humor,
                          confidence: _character.personality.confidence,
                          empathy: _character.personality.empathy,
                          patience: _character.personality.patience,
                          emotionalVolatility:
                              _character.personality.emotionalVolatility,
                        ),
                        story: Story(
                          backstory: backstoryController.text.trim().isNotEmpty
                              ? backstoryController.text.trim()
                              : _character.story.backstory,
                          relationships: _character.story.relationships,
                          experiences: _character.story.experiences,
                          goals: _character.story.goals,
                        ),
                        behavior: Behavior(
                          rules: _character.behavior.rules,
                          likes: updatedLikes,
                          dislikes: updatedDislikes,
                          triggers: _character.behavior.triggers,
                          boundaries: updatedBoundaries,
                        ),
                        secrets: _character.secrets,
                        voice: _character.voice,
                        languages: _character.languages,
                        state: _character.state,
                      );

                      try {
                        await CharacterApi().saveCharacter(updatedCharacter);
                      } catch (e) {
                        debugPrint('Failed to save updated character: $e');
                      }

                      if (!mounted || !ctx.mounted) return;
                      setState(() {
                        _character = updatedCharacter;
                      });
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Persona updated successfully'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
                vertical: 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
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
                      IconButton(
                        tooltip: 'Move to Bin',
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.white54),
                        onPressed: _handleDeleteCharacter,
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: _openEditDialog,
                        icon: const Icon(Icons.tune_rounded, size: 16),
                        label: const Text('Edit Persona'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white70,
                          backgroundColor: Colors.white.withValues(alpha: 0.06),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Character identity
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar placeholder
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: const Color(0xFF171719),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          size: 60,
                          color: Colors.white24,
                        ),
                      ),

                      const SizedBox(width: 28),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Meet',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white38,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _character.name,
                              style: const TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -1.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              [
                                if (_character.age != null)
                                  '${_character.age}',
                                _character.role,
                              ].join(' · '),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 36),

                  // Relationship State & Connection Card (M5)
                  FutureBuilder<Map<String, dynamic>?>(
                    future: _relationshipFuture,
                    builder: (context, snapshot) {
                      final relData = snapshot.data;
                      final connectionLevel = relData?['connection_level'] as String? ??
                          'New Acquaintance';
                      final trust = (relData?['trust'] as num?)?.toInt() ?? 20;
                      final familiarity =
                          (relData?['familiarity'] as num?)?.toInt() ?? 10;
                      final affection =
                          (relData?['affection'] as num?)?.toInt() ?? 15;
                      final respect =
                          (relData?['respect'] as num?)?.toInt() ?? 30;
                      final tension =
                          (relData?['tension'] as num?)?.toInt() ?? 0;
                      final rawMilestones = relData?['milestones'] as List<dynamic>?;
                      final milestones = rawMilestones
                              ?.map((e) => e.toString())
                              .toList() ??
                          [];

                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111113),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.favorite_rounded,
                                  size: 18,
                                  color: Color(0xFFFF5252),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Relationship & Connection',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getConnectionBadgeColor(connectionLevel)
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(100),
                                    border: Border.all(
                                      color: _getConnectionBadgeColor(connectionLevel)
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Text(
                                    connectionLevel,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _getConnectionBadgeColor(connectionLevel),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _MetricProgressBar(
                              label: 'Trust',
                              value: trust,
                              accentColor: const Color(0xFF4CAF50),
                            ),
                            const SizedBox(height: 12),
                            _MetricProgressBar(
                              label: 'Familiarity',
                              value: familiarity,
                              accentColor: const Color(0xFF2196F3),
                            ),
                            const SizedBox(height: 12),
                            _MetricProgressBar(
                              label: 'Affection',
                              value: affection,
                              accentColor: const Color(0xFFE91E63),
                            ),
                            const SizedBox(height: 12),
                            _MetricProgressBar(
                              label: 'Respect',
                              value: respect,
                              accentColor: const Color(0xFFFFB300),
                            ),
                            const SizedBox(height: 12),
                            _MetricProgressBar(
                              label: 'Tension',
                              value: tension,
                              accentColor: tension > 30
                                  ? const Color(0xFFFF5722)
                                  : Colors.white38,
                            ),
                            if (milestones.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              const Divider(color: Colors.white10),
                              const SizedBox(height: 10),
                              const Text(
                                'Milestones',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white38,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: milestones
                                    .map(
                                      (m) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.05),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          m,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Personality
                  const Text(
                    'Personality',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white38,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _character.personality.traits
                        .map(
                          (trait) => _Tag(label: trait),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: 32),

                  // Voice + languages
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _InfoCard(
                          title: 'Voice',
                          icon: Icons.graphic_eq_rounded,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _character.voice.tone,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _character.voice.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: Colors.white38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _InfoCard(
                          title: 'Languages',
                          icon: Icons.translate_rounded,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _character.languages
                                .map(
                                  (language) => _Tag(
                                    label: language,
                                    compact: true,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 48),

                  // CTA
                  AnimatedBuilder(
                    animation: CallSessionManager.instance,
                    builder: (context, _) {
                      final isOnCallWithCharacter = CallSessionManager.instance
                          .isCharacterOnCall(_character.id);

                      return SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              await CharacterApi().saveCharacter(_character);
                            } catch (e) {
                              debugPrint('Character save error: $e');
                            }

                            if (!context.mounted) return;

                            await CallSessionManager.instance.initiateCall(
                              context,
                              _character,
                            );
                          },
                          icon: Icon(
                            isOnCallWithCharacter
                                ? Icons.phone_in_talk_rounded
                                : Icons.call_rounded,
                          ),
                          label: Text(
                            isOnCallWithCharacter
                                ? 'On call with ${_character.name} • Return'
                                : 'Talk to ${_character.name}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isOnCallWithCharacter
                                ? const Color(0xFF2E7D32)
                                : Colors.white,
                            foregroundColor: isOnCallWithCharacter
                                ? Colors.white
                                : Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getConnectionBadgeColor(String level) {
    switch (level) {
      case 'Tense / Strained':
        return const Color(0xFFFF5722);
      case 'Close Connection':
        return const Color(0xFF4CAF50);
      case 'Comfortable':
        return const Color(0xFF00BCD4);
      case 'Getting Familiar':
        return const Color(0xFF9C27B0);
      case 'New Acquaintance':
      default:
        return Colors.white60;
    }
  }
}

class _MetricProgressBar extends StatelessWidget {
  final String label;
  final int value;
  final Color accentColor;

  const _MetricProgressBar({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final clampedValue = (value.clamp(0, 100) / 100.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white70,
              ),
            ),
            Text(
              '$value / 100',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: accentColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: clampedValue,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            valueColor: AlwaysStoppedAnimation<Color>(accentColor),
          ),
        ),
      ],
    );
  }
}

class _EditTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hintText;
  final int maxLines;

  const _EditTextField({
    required this.label,
    required this.controller,
    required this.hintText,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.white60,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 14, color: Colors.white),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
            filled: true,
            fillColor: const Color(0xFF1E1E22),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Colors.white38,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final bool compact;

  const _Tag({
    required this.label,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF151517),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: compact ? 13 : 14,
          color: Colors.white70,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _InfoCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111113),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: Colors.white38,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white38,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}