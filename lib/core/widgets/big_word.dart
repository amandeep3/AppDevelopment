/// The word in play, as large as fits. Hidden while the timer is paused, so a
/// pause cannot be used for extra thinking time. Does not own the word.
library;

import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'shrink_to_fit.dart';

class BigWord extends StatelessWidget {
  const BigWord({super.key, required this.word, required this.hidden});

  final String word;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final text = hidden ? 'Paused' : word;
    return ShrinkToFit(
      child: PopIn(
        key: ValueKey(text),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
