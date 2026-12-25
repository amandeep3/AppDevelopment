/// The first screen: the three games and a way to the player list.
/// Does not own game rules or settings.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/constants.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/truck_art.dart';
import '../roster/roster_controller.dart';
import 'game_art.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PetalStrip(),
            Expanded(child: PageWidth(child: _Games())),
            PetalStrip(flipped: true),
          ],
        ),
      ),
    );
  }
}

class _Games extends StatelessWidget {
  const _Games();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            children: const [
              _Title(),
              SizedBox(height: 8),
              Text('One phone, everyone plays', textAlign: TextAlign.center),
              SizedBox(height: 24),
              _GamePanel(
                art: GameArt.oddOneOut,
                title: 'Odd One Out',
                description: 'One of you has a different word',
                route: Routes.imposter,
                colour: Paints.red,
                edge: Paints.redEdge,
              ),
              _GamePanel(
                art: GameArt.actItOut,
                title: 'Act It Out',
                description: 'Act the word, no talking',
                route: Routes.charades,
                colour: Paints.yellow,
                edge: Paints.yellowEdge,
                ink: Paints.brown,
              ),
              _GamePanel(
                art: GameArt.forehead,
                title: 'Forehead Guess',
                description: 'Hold it up, tilt to answer',
                route: Routes.forehead,
                colour: Paints.green,
                edge: Paints.greenEdge,
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: _PlayersButton(),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          const _TurningFlower(),
          const SizedBox(width: 10),
          Text(
            appTitle,
            style: signStyle(54, color: Paints.yellow).copyWith(
              shadows: const [
                Shadow(color: Paints.red, offset: Offset(2, 2)),
                Shadow(color: Paints.red, offset: Offset(4, 4)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const _TurningFlower(),
        ],
      ),
    );
  }
}

/// Turns once when the app opens, then rests.
class _TurningFlower extends StatelessWidget {
  const _TurningFlower();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: -pi, end: 0),
    duration: motionTime(context, const Duration(milliseconds: 1400)),
    curve: Curves.easeOut,
    builder: (context, angle, child) =>
        Transform.rotate(angle: angle, child: child),
    child: const Flower(colour: Paints.red, size: 48),
  );
}

class _PlayersButton extends ConsumerWidget {
  const _PlayersButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(rosterProvider).value?.players ?? const [];
    final names = players.isEmpty
        ? 'add your group'
        : players.map((p) => p.name).join(', ');
    return OutlinedButton.icon(
      onPressed: () => Navigator.pushNamed(context, Routes.roster),
      icon: const Icon(Icons.group),
      label: Text(
        'Players: $names',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _GamePanel extends StatelessWidget {
  const _GamePanel({
    required this.art,
    required this.title,
    required this.description,
    required this.route,
    required this.colour,
    required this.edge,
    this.ink = Colors.white,
  });

  final GameArt art;
  final String title;
  final String description;
  final String route;
  final Color colour;
  final Color edge;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Material(
        color: colour,
        shape: PaintedBorder(edge: edge),
        child: InkWell(
          customBorder: PaintedBorder(edge: edge),
          onTap: () => Navigator.pushNamed(context, route),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 132),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(child: _words()),
                  const SizedBox(width: 16),
                  GameArtView(art),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _words() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: signStyle(29, color: ink)),
      const SizedBox(height: 4),
      Text(
        description,
        style: TextStyle(color: ink, fontWeight: FontWeight.w700, height: 1.25),
      ),
    ],
  );
}
