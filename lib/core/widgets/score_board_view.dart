/// Lists a ScoreBoard, best first. Does not own the scores.
library;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../models/score_board.dart';
import 'motion.dart';
import 'truck_art.dart';

class ScoreBoardView extends StatelessWidget {
  const ScoreBoardView({super.key, required this.board});

  static const _name = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);

  final ScoreBoard board;

  @override
  Widget build(BuildContext context) {
    // Colours come from the paper, so only sizes are set here.
    final number = signStyle(24, color: Paints.navy);
    return PaperCard(
      child: Column(
        children: [
          for (final row in board.rows)
            ListTile(
              leading: Text('${row.rank}', style: _name),
              title: Text(row.name, style: _name),
              trailing: CountUp(row.score, style: number),
            ),
        ],
      ),
    );
  }
}
