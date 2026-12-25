/// Lets the group tap the one player they agree on, or go back on a tie.
/// Does not know who the imposter is.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/models/player.dart';

class VoteView extends StatelessWidget {
  const VoteView({
    super.key,
    required this.players,
    required this.onPicked,
    required this.onTie,
  });

  final List<Player> players;
  final ValueChanged<Player> onPicked;
  final VoidCallback onTie;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Who is the odd one out?',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Text('Agree on one player.', textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            children: [
              for (final player in players)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FilledButton.tonal(
                    onPressed: () => _confirm(context, player),
                    child: Text(player.name),
                  ),
                ),
            ],
          ),
        ),
        TextButton(
          onPressed: onTie,
          child: const Text("It's a tie. Discuss again"),
        ),
      ],
    );
  }

  /// A stray tap would give the round away, so ask first.
  Future<void> _confirm(BuildContext context, Player player) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pick ${player.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Pick'),
          ),
        ],
      ),
    );
    if (sure == true) onPicked(player);
  }
}
