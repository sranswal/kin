import 'package:flutter/material.dart';
import '../../core/theme/kin_brand.dart';
import '../call/call_session_manager.dart';
import '../character/character_api.dart';
import '../../models/kin_character.dart';

class CharacterPreviewPage extends StatefulWidget {
  final KinCharacter character;

  const CharacterPreviewPage({super.key, required this.character});

  @override
  State<CharacterPreviewPage> createState() => _CharacterPreviewPageState();
}

class _CharacterPreviewPageState extends State<CharacterPreviewPage> {
  late KinCharacter _character;
  Future<Map<String, dynamic>?>? _relationshipFuture;
  Future<List<Map<String, dynamic>>>? _memoriesFuture;

  @override
  void initState() {
    super.initState();
    _character = widget.character;
    _fetchData();
  }

  void _fetchData() {
    setState(() {
      _relationshipFuture = CharacterApi().getRelationship(_character.id);
      _memoriesFuture = CharacterApi().getMemories(_character.id);
    });
  }

  static String _describeTrust(int value) {
    if (value >= 70) return 'High Trust • Confides in you openly';
    if (value >= 40) return 'Building Trust • Shares thoughts comfortably';
    return 'Cautious • Still evaluating connection';
  }

  static String _describeFamiliarity(int value) {
    if (value >= 70) return 'Close • Knows your background & habits';
    if (value >= 40) return 'Familiar • Remembers past conversations';
    return 'Acquaintance • Fresh connection';
  }

  static String _describeAffection(int value) {
    if (value >= 70) return 'Warm • Enjoys every conversation';
    if (value >= 40) return 'Friendly • Positive dynamic';
    return 'Neutral • Polite & reserved';
  }

  static String _describeRespect(int value) {
    if (value >= 70) return 'High Respect • Values your perspective';
    if (value >= 40) return 'Mutual Respect • Listens attentively';
    return 'Developing • Standard dynamic';
  }

  static String _describeTension(int value) {
    if (value >= 50) return 'Tense • Noticeable friction';
    if (value >= 25) return 'Mild Friction • Differing viewpoints';
    return 'Calm • No friction';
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
        backgroundColor: KinBrand.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KinBrand.border),
        ),
        title: Text(
          'Move ${_character.name} to Bin?',
          style: const TextStyle(
            color: KinBrand.seashell,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          "${_character.name}'s memories, relationship history and character profile will be saved so you can restore them anytime.",
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54),
            ),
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
      backgroundColor: KinBrand.cardDark,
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
                        color: KinBrand.seashell,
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
                  'Adjust personality traits, life experience, and conversation preferences.',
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
                  hintText:
                      'Describe their background, daily life, and history.',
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
                  label: 'Conversation Boundaries (comma-separated)',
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
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  actions: [
                    TextButton.icon(
                      onPressed: _openEditDialog,
                      icon: const Icon(Icons.tune_rounded, size: 16),
                      label: const Text('Edit Persona'),
                      style: TextButton.styleFrom(
                        foregroundColor: KinBrand.seashell,
                        backgroundColor: Colors.white.withValues(alpha: 0.06),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                          side: const BorderSide(color: KinBrand.border),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Move to Bin',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.white54,
                      ),
                      onPressed: _handleDeleteCharacter,
                    ),

                    const SizedBox(width: 20),
                  ],
                  title: const KinWordmark(symbolSize: 26, fontSize: 18),
                  centerTitle: false,
                ),
                // Header
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Character Identity Header
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Avatar with gradient border
                            Container(
                              width: 100,
                              height: 100,
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: KinBrand.primaryGradient,
                              ),
                              child: Container(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF1E1E26),
                                ),
                                child: Center(
                                  child: Text(
                                    _character.name.isNotEmpty
                                        ? _character.name[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      color: KinBrand.seashell,
                                      fontSize: 40,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 24),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Character Studio',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: KinBrand.coral,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _character.name,
                                    style: const TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -1.2,
                                      color: KinBrand.seashell,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    [
                                      if (_character.age != null)
                                        '${_character.age}',
                                      _character.role,
                                    ].join(' · '),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.white60,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 36),

                        // Relationship State & Connection Card
                        FutureBuilder<Map<String, dynamic>?>(
                          future: _relationshipFuture,
                          builder: (context, snapshot) {
                            final relData = snapshot.data;
                            final connectionLevel =
                                relData?['connection_level'] as String? ??
                                'New Acquaintance';
                            final trust =
                                (relData?['trust'] as num?)?.toInt() ?? 20;
                            final familiarity =
                                (relData?['familiarity'] as num?)?.toInt() ??
                                10;
                            final affection =
                                (relData?['affection'] as num?)?.toInt() ?? 15;
                            final respect =
                                (relData?['respect'] as num?)?.toInt() ?? 30;
                            final tension =
                                (relData?['tension'] as num?)?.toInt() ?? 0;
                            final rawMilestones =
                                relData?['milestones'] as List<dynamic>?;
                            final milestones =
                                rawMilestones
                                    ?.map((e) => e.toString())
                                    .toList() ??
                                [];

                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                color: KinBrand.cardDark,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: KinBrand.border),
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
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: KinBrand.seashell,
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _getConnectionBadgeColor(
                                            connectionLevel,
                                          ).withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(
                                            100,
                                          ),
                                          border: Border.all(
                                            color: _getConnectionBadgeColor(
                                              connectionLevel,
                                            ).withValues(alpha: 0.4),
                                          ),
                                        ),
                                        child: Text(
                                          connectionLevel,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: _getConnectionBadgeColor(
                                              connectionLevel,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  _MetricProgressBar(
                                    label: 'Trust',
                                    description: _describeTrust(trust),
                                    value: trust,
                                    accentColor: const Color(0xFF4CAF50),
                                  ),
                                  const SizedBox(height: 14),
                                  _MetricProgressBar(
                                    label: 'Familiarity',
                                    description: _describeFamiliarity(
                                      familiarity,
                                    ),
                                    value: familiarity,
                                    accentColor: const Color(0xFF2196F3),
                                  ),
                                  const SizedBox(height: 14),
                                  _MetricProgressBar(
                                    label: 'Affection',
                                    description: _describeAffection(affection),
                                    value: affection,
                                    accentColor: const Color(0xFFE91E63),
                                  ),
                                  const SizedBox(height: 14),
                                  _MetricProgressBar(
                                    label: 'Respect',
                                    description: _describeRespect(respect),
                                    value: respect,
                                    accentColor: const Color(0xFFFFB300),
                                  ),
                                  const SizedBox(height: 14),
                                  _MetricProgressBar(
                                    label: 'Tension',
                                    description: _describeTension(tension),
                                    value: tension,
                                    accentColor: tension > 30
                                        ? const Color(0xFFFF5722)
                                        : Colors.white38,
                                  ),
                                  if (milestones.isNotEmpty) ...[
                                    const SizedBox(height: 20),
                                    const Divider(color: KinBrand.border),
                                    const SizedBox(height: 12),
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.stars_rounded,
                                          size: 16,
                                          color: KinBrand.coral,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Milestones Reached',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: KinBrand.seashell,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: milestones
                                          .map(
                                            (m) => Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: KinBrand.coral
                                                    .withValues(alpha: 0.1),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: KinBrand.coral
                                                      .withValues(alpha: 0.25),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons.star_rounded,
                                                    size: 13,
                                                    color: KinBrand.coral,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    m,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: KinBrand.seashell,
                                                    ),
                                                  ),
                                                ],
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

                        const SizedBox(height: 24),

                        // Persistent Memories Section
                        _buildMemoriesSection(),

                        const SizedBox(height: 28),

                        // Personality
                        const Text(
                          'Personality',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white54,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _character.personality.traits
                              .map((trait) => _Tag(label: trait))
                              .toList(),
                        ),

                        const SizedBox(height: 28),

                        // Voice + languages
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _InfoCard(
                                title: 'Voice Style',
                                icon: Icons.graphic_eq_rounded,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _character.voice.tone,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: KinBrand.seashell,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _character.voice.description,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.5,
                                        color: Colors.white54,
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

                        const SizedBox(height: 44),

                        // Primary Call CTA
                        AnimatedBuilder(
                          animation: CallSessionManager.instance,
                          builder: (context, _) {
                            final isOnCallWithCharacter = CallSessionManager
                                .instance
                                .isCharacterOnCall(_character.id);

                            return Container(
                              width: double.infinity,
                              height: 58,
                              decoration: BoxDecoration(
                                gradient: isOnCallWithCharacter
                                    ? null
                                    : KinBrand.primaryGradient,
                                color: isOnCallWithCharacter
                                    ? const Color(0xFF2E7D32)
                                    : null,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        (isOnCallWithCharacter
                                                ? const Color(0xFF2E7D32)
                                                : KinBrand.coral)
                                            .withValues(alpha: 0.3),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  try {
                                    await CharacterApi().saveCharacter(
                                      _character,
                                    );
                                  } catch (e) {
                                    debugPrint('Character save error: $e');
                                  }

                                  if (!context.mounted) return;

                                  await CallSessionManager.instance
                                      .initiateCall(context, _character);
                                },
                                icon: Icon(
                                  isOnCallWithCharacter
                                      ? Icons.phone_in_talk_rounded
                                      : Icons.call_rounded,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  isOnCallWithCharacter
                                      ? 'On call with ${_character.name} • Return to Call'
                                      : 'Talk to ${_character.name}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMemoriesSection() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _memoriesFuture,
      builder: (context, snapshot) {
        final memories = snapshot.data ?? [];
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: KinBrand.cardDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: KinBrand.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.psychology_outlined,
                    size: 20,
                    color: KinBrand.coral,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'What ${_character.name} Remembers',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: KinBrand.seashell,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: KinBrand.coral.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: KinBrand.coral.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      '${memories.length} Memories',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: KinBrand.coral,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: KinBrand.coral,
                    ),
                  ),
                )
              else if (memories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Talk to ${_character.name} to form lasting memories across your conversations.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white54,
                      height: 1.4,
                    ),
                  ),
                )
              else
                Column(
                  children: memories.take(10).map((mem) {
                    final content = mem['content']?.toString() ?? '';
                    final category = mem['category']?.toString() ?? 'fact';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: KinBrand.cardSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: KinBrand.borderLight),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: KinBrand.coral.withValues(alpha: 0.8),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_character.name} remembers:',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: KinBrand.coral,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  content,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: KinBrand.seashell,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              category,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: Colors.white54,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        );
      },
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
  final String description;
  final int value;
  final Color accentColor;

  const _MetricProgressBar({
    required this.label,
    required this.description,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final clampedValue = (value.clamp(0, 100) / 100.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: KinBrand.secondarySurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KinBrand.borderSubtle, width: 0.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: KinBrand.seashell,
                ),
              ),
              Text(
                '$value%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            description,
            style: const TextStyle(fontSize: 12, color: Colors.white60),
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: clampedValue,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
        ],
      ),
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
            fillColor: KinBrand.cardSurface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: KinBrand.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: KinBrand.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: KinBrand.coral),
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

  const _Tag({required this.label, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: KinBrand.cardSurface,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: KinBrand.border),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: compact ? 13 : 14, color: KinBrand.seashell),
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
        color: KinBrand.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KinBrand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: KinBrand.coral),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: KinBrand.seashell,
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
