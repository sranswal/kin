import 'package:flutter/material.dart';
import '../../core/theme/kin_brand.dart';
import '../../models/kin_character.dart';
import 'character_api.dart';

class KinBinPage extends StatefulWidget {
  final CharacterApi? api;

  const KinBinPage({super.key, this.api});

  @override
  State<KinBinPage> createState() => _KinBinPageState();
}

class _KinBinPageState extends State<KinBinPage> {
  late final CharacterApi _api;
  List<KinCharacter> _binCharacters = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? CharacterApi();
    _loadBin();
  }

  Future<void> _loadBin() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final list = await _api.listBin();
      if (!mounted) return;
      setState(() {
        _binCharacters = list;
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

  Future<void> _restoreCharacter(KinCharacter character) async {
    try {
      await _api.restoreCharacter(character.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${character.name} restored'),
          duration: const Duration(seconds: 2),
        ),
      );
      _loadBin();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to restore character: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _permanentlyDeleteCharacter(KinCharacter character) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KinBrand.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KinBrand.border),
        ),
        title: Text(
          'Delete ${character.name} permanently?',
          style: const TextStyle(
            color: KinBrand.seashell,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'This will permanently delete this character, memories, relationship history, and all conversation records.\n\nThis cannot be undone.',
          style: TextStyle(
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
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await _api.permanentlyDeleteCharacter(character.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${character.name} permanently deleted'),
          duration: const Duration(seconds: 2),
        ),
      );
      _loadBin();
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

  Future<void> _emptyBin() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KinBrand.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KinBrand.border),
        ),
        title: const Text(
          'Empty Bin?',
          style: TextStyle(
            color: KinBrand.seashell,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'This will permanently delete all characters currently in the Bin.\n\nThis action cannot be undone.',
          style: TextStyle(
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
            child: const Text('Empty Bin'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      final count = await _api.emptyBin();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bin emptied ($count characters deleted)'),
          duration: const Duration(seconds: 2),
        ),
      );
      _loadBin();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to empty bin: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KinBrand.bgDark,
      appBar: AppBar(
        backgroundColor: KinBrand.bgDark,
        elevation: 0,
        title: Text(
          'Bin (${_binCharacters.length})',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
            color: KinBrand.seashell,
          ),
        ),
        actions: [
          if (_binCharacters.isNotEmpty)
            TextButton.icon(
              onPressed: _emptyBin,
              icon: const Icon(Icons.delete_sweep_rounded, size: 18),
              label: const Text('Empty Bin'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFEF4444),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: _buildBody(),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _binCharacters.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: KinBrand.coral),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Failed to load bin: $_error',
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      );
    }

    if (_binCharacters.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_outline_rounded,
              size: 64,
              color: Colors.white.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 16),
            const Text(
              'Bin is empty',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: KinBrand.seashell,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Characters you move to the Bin will appear here.',
              style: TextStyle(fontSize: 14, color: Colors.white38),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: _binCharacters.length,
      itemBuilder: (context, index) {
        final character = _binCharacters[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: KinBrand.primarySurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: KinBrand.border,
              width: 0.8,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 10,
            ),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF1E1E26),
              radius: 22,
              child: Text(
                character.name.isNotEmpty ? character.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: KinBrand.seashell,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              character.name,
              style: const TextStyle(
                color: KinBrand.seashell,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${character.role} · Put away',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                ),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _restoreCharacter(character),
                  icon: const Icon(Icons.restore_rounded, size: 16),
                  label: const Text('Restore', style: TextStyle(fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _permanentlyDeleteCharacter(character),
                  icon: const Icon(Icons.delete_forever_rounded),
                  color: const Color(0xFFEF4444),
                  tooltip: 'Delete Permanently',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
