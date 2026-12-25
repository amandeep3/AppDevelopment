/// Asks before the back button or gesture ends a game in progress.
/// Does not own any game state. Navigator.pop from code skips the question.
library;

import 'package:material_ui/material_ui.dart';

class LeaveGuard extends StatelessWidget {
  const LeaveGuard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirm(context);
      },
      child: child,
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave this game?'),
        content: const Text('The scores will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep playing'),
          ),
        ],
      ),
    );
    if (leave == true && context.mounted) Navigator.pop(context);
  }
}
