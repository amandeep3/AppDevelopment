/// Building blocks shared by every game's setup screen.
/// Does not own any game's options or rules.
library;

import 'package:material_ui/material_ui.dart';

import '../models/player.dart';
import 'how_to_play.dart';
import 'truck_art.dart';

/// A scrolling page of options above one start button.
class SetupScaffold extends StatelessWidget {
  const SetupScaffold({
    super.key,
    required this.title,
    required this.startLabel,
    required this.onStart,
    required this.howToPlay,
    required this.children,
  });

  final String title;

  /// Also says what is missing while [onStart] is null.
  final String startLabel;
  final VoidCallback? onStart;
  final HowToPlayButton howToPlay;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PaintedAppBar(title),
      body: SafeArea(
        child: PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [howToPlay, ...children],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: FilledButton(
                  onPressed: onStart,
                  child: Text(startLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SetupHeading extends StatelessWidget {
  const SetupHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}

/// Everyone in the roster, each tapped in or out of this game.
class PlayerChips extends StatelessWidget {
  const PlayerChips({
    super.key,
    required this.everyone,
    required this.sittingOut,
    required this.onToggled,
    required this.onEditPlayers,
  });

  final List<Player> everyone;
  final Set<int> sittingOut;
  final ValueChanged<int> onToggled;
  final VoidCallback onEditPlayers;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final player in everyone)
          FilterChip(
            label: Text(player.name, style: const TextStyle(fontSize: 18)),
            padding: const EdgeInsets.all(10),
            selected: !sittingOut.contains(player.id),
            onSelected: (_) => onToggled(player.id),
          ),
        TextButton.icon(
          onPressed: onEditPlayers,
          icon: const Icon(Icons.person_add),
          label: const Text('Edit players'),
        ),
      ],
    );
  }
}

/// A number with minus and plus buttons that stop at the limits.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
  });

  /// The value in words, such as "3 min".
  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: 'Less',
          onPressed: value - step >= min ? () => onChanged(value - step) : null,
          icon: const Icon(Icons.remove),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'More',
          onPressed: value + step <= max ? () => onChanged(value + step) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// One choice from a short row, such as 30, 60 or 90 seconds.
class ChoiceRow<T extends Object> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      segments: [
        for (final MapEntry(:key, :value) in options.entries)
          ButtonSegment(value: key, label: Text(value)),
      ],
      selected: {selected},
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(48, 56),
        textStyle: Theme.of(context).textTheme.bodyLarge,
      ),
      onSelectionChanged: (chosen) => onChanged(chosen.single),
    );
  }
}
