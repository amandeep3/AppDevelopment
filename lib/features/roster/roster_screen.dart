/// Lists players and lets the group add, rename and remove them.
/// Does not own the rules or storage behind those actions.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/player.dart';
import '../../core/models/roster.dart';
import '../../core/widgets/truck_art.dart';
import 'player_name_dialog.dart';
import 'roster_controller.dart';

class RosterScreen extends ConsumerWidget {
  const RosterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roster = ref.watch(rosterProvider);
    return Scaffold(
      appBar: const PaintedAppBar('Players'),
      body: SafeArea(
        child: PageWidth(
          child: switch (roster) {
            AsyncData(:final value) => _RosterBody(roster: value),
            AsyncError() => _LoadError(
              onRetry: () => ref.invalidate(rosterProvider),
            ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Could not load your players.'),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

class _RosterBody extends ConsumerWidget {
  const _RosterBody({required this.roster});

  final Roster roster;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: roster.players.isEmpty
              ? const Center(child: Text('No players yet. Add your group!'))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  children: [
                    for (final player in roster.players)
                      _PlayerTile(
                        key: ValueKey(player.id),
                        player: player,
                        onEdit: () => _edit(context, ref, player),
                        onRemove: () => _remove(context, ref, player),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () => _add(context, ref),
            icon: const Icon(Icons.person_add),
            label: const Text('Add player'),
          ),
        ),
      ],
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => PlayerNameDialog(
        title: 'Add player',
        // Read afresh each time, as the dialog can add several.
        validate: (n) => ref.read(rosterProvider).requireValue.validateName(n),
        onAddAnother: (n) =>
            _save(context, ref.read(rosterProvider.notifier).add(n)),
      ),
    );
    if (name == null || !context.mounted) return;
    await _save(context, ref.read(rosterProvider.notifier).add(name));
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Player player) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => PlayerNameDialog(
        title: 'Edit name',
        initialName: player.name,
        validate: (n) => roster.validateName(n, editingId: player.id),
      ),
    );
    if (name == null || !context.mounted) return;
    await _save(
      context,
      ref.read(rosterProvider.notifier).rename(player.id, name),
    );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    Player player,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _RemoveDialog(name: player.name),
    );
    if (confirmed != true || !context.mounted) return;
    await _save(context, ref.read(rosterProvider.notifier).remove(player.id));
  }

  /// Tells the group if a change is on screen but did not reach storage.
  Future<void> _save(BuildContext context, Future<void> change) async {
    try {
      await change;
    } on Exception {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save this change.')),
      );
    }
  }
}

class _RemoveDialog extends StatelessWidget {
  const _RemoveDialog({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Remove $name?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Remove'),
        ),
      ],
    );
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({
    super.key,
    required this.player,
    required this.onEdit,
    required this.onRemove,
  });

  final Player player;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      child: ListTile(
        minTileHeight: 68,
        title: Text(
          player.name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onEdit,
              tooltip: 'Edit ${player.name}',
              icon: const Icon(Icons.edit),
            ),
            IconButton(
              onPressed: onRemove,
              tooltip: 'Remove ${player.name}',
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}
