/// The word in play, as large as fits. Hidden while the timer is paused, so a
/// pause cannot be used for extra thinking time. Does not own the word.
library;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'fitted_word.dart';
import 'motion.dart';
import 'truck_art.dart';

class BigWord extends StatelessWidget {
  const BigWord({
    super.key,
    required this.word,
    required this.hidden,
    this.size = 72,
    this.flash,
  });

  final String word;
  final bool hidden;
  final double size;

  /// Colours the whole board for a moment, to be seen from across the room.
  final Color? flash;

  @override
  Widget build(BuildContext context) {
    final text = hidden ? 'Paused' : word;
    return WordPanel(
      colour: flash ?? Paints.yellow,
      flowers: flash == null,
      child: PopIn(
        key: ValueKey(text),
        child: FittedWord(
          text,
          largest: size,
          colour: flash == null ? Paints.wordRed : Colors.white,
        ),
      ),
    );
  }
}
