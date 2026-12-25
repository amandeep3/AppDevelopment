import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khel_toli/core/widgets/fitted_word.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (text, size) in [
    ('Night watchman', const Size(280, 400)),
    ('Dilwale Dulhania Le Jayenge', const Size(250, 90)),
    ('Yorker', const Size(600, 200)),
  ]) {
    testWidgets('$text keeps every word whole', (t) async {
      await t.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox.fromSize(
              size: size,
              child: FittedWord(text, largest: 130, colour: Colors.white),
            ),
          ),
        ),
      );
      final shown = t.renderObject<RenderParagraph>(find.text(text));
      expect(shown.size.height, lessThanOrEqualTo(size.height));
      for (final word in RegExp(r'\S+').allMatches(text)) {
        final lines = shown.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        );
        expect(lines.map((b) => b.top).toSet().length, 1, reason: word[0]);
      }
    });
  }
}
