/// Lists a ScoreBoard, best first. Does not own the scores.
library;

import 'package:material_ui/material_ui.dart';

import '../models/score_board.dart';
import 'motion.dart';

class ScoreBoardView extends StatelessWidget {
  const ScoreBoardView({super.key, required this.board});

  final ScoreBoard board;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        children: [
          for (final row in board.rows)
            ListTile(
              leading: Text('${row.rank}', style: theme.textTheme.bodyLarge),
              title: Text(row.name, style: theme.textTheme.bodyLarge),
              trailing: CountUp(row.score, style: theme.textTheme.titleLarge),
            ),
        ],
      ),
    );
  }
}
