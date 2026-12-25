/// Wraps text at the available width, then shrinks the whole child if it is
/// still too tall. For small phones and large text settings.
/// Needs a bounded width and height. Does not own what it shows.
library;

import 'package:material_ui/material_ui.dart';

class ShrinkToFit extends StatelessWidget {
  const ShrinkToFit({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LayoutBuilder(
        builder: (context, box) => FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}
