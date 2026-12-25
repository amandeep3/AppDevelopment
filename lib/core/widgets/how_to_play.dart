/// The "How to play" button and the sheet it opens.
/// Does not own the wording; each game passes its own steps.
library;

import 'package:material_ui/material_ui.dart';

class HowToPlayButton extends StatelessWidget {
  const HowToPlayButton({
    super.key,
    required this.steps,
    required this.scoring,
  });

  final List<String> steps;
  final String scoring;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _RulesSheet(steps: steps, scoring: scoring),
    ),
    icon: const Icon(Icons.help_outline),
    label: const Text('How to play'),
  );
}

class _RulesSheet extends StatelessWidget {
  const _RulesSheet({required this.steps, required this.scoring});

  final List<String> steps;
  final String scoring;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('How to play', style: theme.headlineMedium),
          const SizedBox(height: 16),
          for (final (i, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${i + 1}.  ', style: theme.bodyLarge),
                  Expanded(child: Text(step)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text('Scoring', style: theme.titleLarge),
          const SizedBox(height: 4),
          Text(scoring),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
