/// Collects what a game of Odd One Out needs: players, deck and options.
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
import 'imposter_game_screen.dart';
import 'imposter_round.dart';
import 'imposter_settings.dart';
import 'imposter_settings_controller.dart';

class ImposterSetupScreen extends ConsumerStatefulWidget {
  const ImposterSetupScreen({super.key});

  @override
  ConsumerState<ImposterSetupScreen> createState() =>
      _ImposterSetupScreenState();
}

class _ImposterSetupScreenState extends ConsumerState<ImposterSetupScreen> {
  final Set<int> _sittingOut = {};
  Deck? _deck;

  String? _problem(int playing) {
    if (playing < ImposterRound.minPlayers) return 'Choose at least 3 players';
    if (playing > ImposterRound.maxPlayers) return 'Choose 15 players or fewer';
    return _deck == null ? 'Choose a deck' : null;
  }

  void _change(void Function(ImposterSettings) edit) =>
      ref.read(imposterSettingsProvider.notifier).change(edit).ignore();

  void _start(List<Player> players, ImposterSettings settings) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ImposterGameScreen(
          players: players,
          deck: _deck!,
          settings: settings,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final everyone = ref.watch(rosterProvider).value?.players ?? const [];
    final settings =
        ref.watch(imposterSettingsProvider).value ?? ImposterSettings();
    final playing = [
      for (final p in everyone)
        if (!_sittingOut.contains(p.id)) p,
    ];
    final problem = _problem(playing.length);

    return SetupScaffold(
      title: 'Odd One Out',
      startLabel: problem ?? 'Start with ${playing.length} players',
      onStart: problem == null ? () => _start(playing, settings) : null,
      howToPlay: const HowToPlayButton(
        steps: [
          'Pass the phone around. Each player looks at their word in secret.',
          'One player, the imposter, has a different word, or no word in Classic mode.',
          'Take turns giving a clue about your word. Do not say the word.',
          'Agree on who the odd one out is and tap their name.',
          "A caught imposter gets one guess at everyone else's word.",
        ],
        scoring: 'The imposter gets 2 points for getting away or guessing right. Otherwise everyone else gets 1 point.',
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
        const SetupHeading('Mode'),
        _ModePicker(
          mode: settings.mode,
          onChanged: (mode) => _change((s) => s.mode = mode),
        ),
        const SetupHeading('Discussion time'),
        NumberStepper(
          label: '${settings.discussionMinutes} min',
          value: settings.discussionMinutes,
          min: ImposterSettings.minMinutes,
          max: ImposterSettings.maxMinutes,
          onChanged: (v) => _change((s) => s.discussionMinutes = v),
        ),
      ],
    );
  }
}

class _ModePicker extends StatelessWidget {
  const _ModePicker({required this.mode, required this.onChanged});

  final ImposterMode mode;
  final ValueChanged<ImposterMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceRow<ImposterMode>(
          options: const {
            ImposterMode.twist: 'Twist',
            ImposterMode.classic: 'Classic',
          },
          selected: mode,
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
        Text(switch (mode) {
          ImposterMode.twist =>
            'The imposter gets a similar word and is not told.',
          ImposterMode.classic => 'The imposter knows they have no word.',
        }),
      ],
    );
  }
}
