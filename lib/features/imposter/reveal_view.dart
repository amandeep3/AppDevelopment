/// Shows one player their secret word, only while they press and hold.
/// Does not own whose turn it is. Give it a new key for every player.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/models/player.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/shrink_to_fit.dart';

class RevealView extends StatefulWidget {
  const RevealView({
    super.key,
    required this.player,
    required this.word,
    required this.isLast,
    required this.onDone,
  });

  final Player player;

  /// Null tells the player they are the imposter.
  final String? word;
  final bool isLast;
  final VoidCallback onDone;

  @override
  State<RevealView> createState() => _RevealViewState();
}

class _RevealViewState extends State<RevealView> {
  late final AppLifecycleListener _lifecycle;
  bool _holding = false;
  bool _seen = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: _hide);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _show() => setState(() => _holding = _seen = true);

  void _hide() {
    if (_holding) setState(() => _holding = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Pass to', textAlign: TextAlign.center),
        Text(
          widget.player.name,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),
        Expanded(
          child: Listener(
            onPointerDown: (_) => _show(),
            onPointerUp: (_) => _hide(),
            onPointerCancel: (_) => _hide(),
            child: _SecretCard(holding: _holding, word: widget.word),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _seen && !_holding ? widget.onDone : null,
          child: Text(widget.isLast ? 'Start discussion' : 'Next player'),
        ),
      ],
    );
  }
}

class _SecretCard extends StatelessWidget {
  const _SecretCard({required this.holding, required this.word});

  final bool holding;
  final String? word;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: holding ? scheme.primaryContainer : null,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ShrinkToFit(child: holding ? _secret(context) : _hint()),
      ),
    );
  }

  Widget _hint() => const Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.touch_app, size: 72),
      SizedBox(height: 16),
      Text(
        'Press and hold to see your word.\nLet go to hide it.',
        textAlign: TextAlign.center,
      ),
    ],
  );

  /// Pops in when shown. Hiding is instant, so nothing lingers on screen.
  Widget _secret(BuildContext context) => PopIn(
    child: Text(
      word ?? 'You are the imposter.\nYou have no word.',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.headlineMedium,
    ),
  );
}
