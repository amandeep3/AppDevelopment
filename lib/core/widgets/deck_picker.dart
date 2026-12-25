/// Lets the group choose a deck. Shows a lock and a "Coming soon" sheet for
/// decks that are not open. Does not own the chosen deck or the unlock rules.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../models/deck.dart';
import '../services/providers.dart';
import 'truck_art.dart';

class DeckPicker extends ConsumerWidget {
  const DeckPicker({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  final String? selectedId;
  final ValueChanged<Deck> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entitlements = ref.watch(entitlementsProvider);
    return switch (ref.watch(decksProvider)) {
      AsyncData(:final value) => Column(
        children: [
          for (final deck in value)
            _DeckTile(
              deck: deck,
              open: entitlements.canPlay(deck),
              selected: deck.id == selectedId,
              onSelected: onSelected,
            ),
        ],
      ),
      AsyncError() => const Text('Could not load the decks.'),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _DeckTile extends StatelessWidget {
  const _DeckTile({
    required this.deck,
    required this.open,
    required this.selected,
    required this.onSelected,
  });

  final Deck deck;
  final bool open;
  final bool selected;
  final ValueChanged<Deck> onSelected;

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      colour: selected ? Paints.yellow : Colors.white,
      child: ListTile(
        minTileHeight: 64,
        selected: selected,
        selectedColor: Paints.brown,
        title: Text(
          deck.title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${deck.cards.length} cards'),
        trailing: switch ((open, selected)) {
          (false, _) => const Icon(Icons.lock, semanticLabel: 'Locked'),
          (true, true) => const Icon(Icons.check_circle),
          (true, false) => null,
        },
        onTap: () => open ? onSelected(deck) : _showComingSoon(context),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => _ComingSoonSheet(title: deck.title),
    );
  }
}

class _ComingSoonSheet extends StatelessWidget {
  const _ComingSoonSheet({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Coming soon', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('The $title deck is not open yet.'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }
}
