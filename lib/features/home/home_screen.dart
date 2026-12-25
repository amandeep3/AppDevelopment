/// The first screen: the three games and a way to the player list.
/// Does not own game rules or settings.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/constants.dart';
import '../../app/routes.dart';
import '../roster/roster_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(appTitle, style: Theme.of(context).textTheme.headlineMedium),
            const Text('One phone. Everyone plays.'),
            const SizedBox(height: 20),
            const _PlayersButton(),
            const SizedBox(height: 20),
            const _GameCard(
              icon: Icons.theater_comedy,
              title: 'Odd One Out',
              description: 'One of you has a different word. Find them.',
              route: Routes.imposter,
            ),
            const _GameCard(
              icon: Icons.directions_run,
              title: 'Act It Out',
              description: 'Act the word without speaking.',
              route: Routes.charades,
            ),
            const _GameCard(
              icon: Icons.screen_rotation,
              title: 'Forehead Guess',
              description: 'Hold the phone up and guess from the clues.',
              route: Routes.forehead,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayersButton extends ConsumerWidget {
  const _PlayersButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(rosterProvider).value?.players.length;
    return FilledButton.icon(
      onPressed: () => Navigator.pushNamed(context, Routes.roster),
      icon: const Icon(Icons.group),
      label: Text(count == null ? 'Players' : 'Players ($count)'),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String description;
  final String route;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 48, color: theme.colorScheme.primary),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleLarge),
                    Text(description),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
