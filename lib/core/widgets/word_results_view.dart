/// Lists the words of a finished turn, marked guessed or passed.
/// Does not own the scoring.
library;

import 'package:material_ui/material_ui.dart';

import '../models/word_turn.dart';

class WordResultsView extends StatelessWidget {
  const WordResultsView({super.key, required this.results});

  final List<WordResult> results;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (results.isEmpty) {
      return const Text('No words this time.', textAlign: TextAlign.center);
    }
    return Column(
      children: [
        for (final result in results)
          ListTile(
            leading: Icon(
              result.guessed ? Icons.check_circle : Icons.redo,
              color: result.guessed ? scheme.primary : scheme.outline,
              semanticLabel: result.guessed ? 'Guessed' : 'Passed',
            ),
            title: Text(result.word, style: const TextStyle(fontSize: 20)),
          ),
      ],
    );
  }
}
