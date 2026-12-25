/// Collects what Forehead Guess needs: players, deck and round length.
/// Does not own the roster, the decks or the game itself.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/models/deck.dart';
import '../../core/models/player.dart';
import '../../core/widgets/deck_picker.dart';
import '../../core/widgets/how_to_play.dart';
import '../../core/widgets/setup_parts.dart';
import '../roster/roster_controller.dart';
import 'forehead_game_screen.dart';
import 'forehead_settings.dart';
import 'forehead_settings_controller.dart';

class ForeheadSetupScreen extends ConsumerStatefulWidget {
  const ForeheadSetupScreen({super.key});

  @override
  ConsumerState<ForeheadSetupScreen> createState() =>
      _ForeheadSetupScreenState();
}

class _ForeheadSetupScreenState extends ConsumerState<ForeheadSetupScreen> {
  final Set<int> _sittingOut = {};
  Deck? _deck;

  void _start(List<Player> players, ForeheadSettings settings) =>
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ForeheadGameScreen(
            players: players,
            deck: _deck!,
            settings: settings,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final everyone = ref.watch(rosterProvider).value?.players ?? const [];
    final settings =
        ref.watch(foreheadSettingsProvider).value ?? ForeheadSettings();
    final playing = [
      for (final p in everyone)
        if (!_sittingOut.contains(p.id)) p,
    ];
    final problem = playing.isEmpty
        ? 'Choose at least 1 player'
        : (_deck == null ? 'Choose a deck' : null);

    return SetupScaffold(
      title: 'Forehead Guess',
      startLabel: problem ?? 'Start',
      onStart: problem == null ? () => _start(playing, settings) : null,
      howToPlay: const HowToPlayButton(
        steps: [
          'Hold the phone sideways on your forehead, screen out.',
          'Your friends give clues without saying the word.',
          'Got it? Tilt the screen down to the floor. To pass, tilt it up to the ceiling.',
          'Bring the phone upright again for the next word.',
        ],
        scoring: 'Each word you guess is 1 point. Passing is free.',
      ),
      children: [
        const SetupHeading('Who is playing?'),
        PlayerChips(
          everyone: everyone,
          sittingOut: _sittingOut,
          onToggled: (id) => setState(() {
            if (!_sittingOut.remove(id)) _sittingOut.add(id);
          }),
          onEditPlayers: () => Navigator.pushNamed(context, Routes.roster),
        ),
        const SetupHeading('Deck'),
        DeckPicker(
          selectedId: _deck?.id,
          onSelected: (deck) => setState(() => _deck = deck),
        ),
        const SetupHeading('Round length'),
        ChoiceRow<int>(
          options: {
            for (final s in ForeheadSettings.allowedSeconds) s: '$s sec',
          },
          selected: settings.roundSeconds,
          onChanged: (v) => ref
              .read(foreheadSettingsProvider.notifier)
              .change((s) => s.roundSeconds = v)
              .ignore(),
        ),
      ],
    );
  }
}
