/// Collects what a game of Act It Out needs: teams, deck and options.
/// Does not own the roster, the decks or the game itself.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/models/deck.dart';
import '../../core/models/player.dart';
import '../../core/models/team.dart';
import '../../core/services/providers.dart';
import '../../core/widgets/deck_picker.dart';
import '../../core/widgets/how_to_play.dart';
import '../../core/widgets/setup_parts.dart';
import '../roster/roster_controller.dart';
import 'charades_game_screen.dart';
import 'charades_settings.dart';
import 'charades_settings_controller.dart';

class CharadesSetupScreen extends ConsumerStatefulWidget {
  const CharadesSetupScreen({super.key});

  @override
  ConsumerState<CharadesSetupScreen> createState() =>
      _CharadesSetupScreenState();
}

class _CharadesSetupScreenState extends ConsumerState<CharadesSetupScreen> {
  final Set<int> _sittingOut = {};
  Deck? _deck;

  /// Player ids in shuffled order. Players added later go to the end.
  List<int> _order = [];

  List<Player> _playing(List<Player> everyone) {
    int place(Player p) {
      final i = _order.indexOf(p.id);
      return i < 0 ? _order.length + everyone.indexOf(p) : i;
    }

    return [
      for (final p in everyone)
        if (!_sittingOut.contains(p.id)) p,
    ]..sort((a, b) => place(a).compareTo(place(b)));
  }

  void _shuffle(List<Player> players) => setState(() {
    _order = [for (final p in players) p.id]..shuffle(ref.read(randomProvider));
  });

  void _change(void Function(CharadesSettings) edit) =>
      ref.read(charadesSettingsProvider.notifier).change(edit).ignore();

  void _start(List<Team> teams, CharadesSettings settings) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          CharadesGameScreen(teams: teams, deck: _deck!, settings: settings),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final everyone = ref.watch(rosterProvider).value?.players ?? const [];
    final settings =
        ref.watch(charadesSettingsProvider).value ?? CharadesSettings();
    final playing = _playing(everyone);
    final teams = splitIntoTeams(playing, settings.teamCount);

    return SetupScaffold(
      title: 'Act It Out',
      startLabel: _deck == null ? 'Choose a deck' : 'Start',
      onStart: _deck == null ? null : () => _start(teams, settings),
      howToPlay: const HowToPlayButton(
        steps: [
          'The actor takes the phone and reads the word in secret.',
          'Act it out. No talking, no pointing at things.',
          'Tap Correct when your team gets it, or Skip for a new word.',
          'When time is up, pass the phone to the next team.',
        ],
        scoring: 'Each correct word is 1 point. Skipping is free. The most points wins.',
      ),
      children: [
        const SetupHeading('Teams'),
        ChoiceRow<int>(
          options: const {1: 'Solo', 2: '2', 3: '3', 4: '4'},
          selected: settings.teamCount,
          onChanged: (v) => _change((s) => s.teamCount = v),
        ),
        const SizedBox(height: 12),
        PlayerChips(
          everyone: everyone,
          sittingOut: _sittingOut,
          onToggled: (id) => setState(() {
            if (!_sittingOut.remove(id)) _sittingOut.add(id);
          }),
          onEditPlayers: () => Navigator.pushNamed(context, Routes.roster),
        ),
        if (teams.length > 1)
          _TeamList(teams: teams, onShuffle: () => _shuffle(playing)),
        const SetupHeading('Deck'),
        DeckPicker(
          selectedId: _deck?.id,
          onSelected: (deck) => setState(() => _deck = deck),
        ),
        const SetupHeading('Time per turn'),
        NumberStepper(
          label: '${settings.turnSeconds} sec',
          value: settings.turnSeconds,
          min: CharadesSettings.minSeconds,
          max: CharadesSettings.maxSeconds,
          step: 15,
          onChanged: (v) => _change((s) => s.turnSeconds = v),
        ),
        const SetupHeading('Rounds'),
        NumberStepper(
          label: '${settings.rounds}',
          value: settings.rounds,
          min: CharadesSettings.minRounds,
          max: CharadesSettings.maxRounds,
          onChanged: (v) => _change((s) => s.rounds = v),
        ),
      ],
    );
  }
}

class _TeamList extends StatelessWidget {
  const _TeamList({required this.teams, required this.onShuffle});

  final List<Team> teams;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        for (final team in teams) Text('${team.name}: ${_members(team)}'),
        TextButton.icon(
          onPressed: onShuffle,
          icon: const Icon(Icons.shuffle),
          label: const Text('Shuffle teams'),
        ),
      ],
    );
  }

  String _members(Team team) => team.members.isEmpty
      ? 'anyone'
      : team.members.map((p) => p.name).join(', ');
}
