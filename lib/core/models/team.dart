/// A group that scores together, and the split of players into teams.
/// Does not own scores or turn order between teams.
library;

import 'player.dart';

class Team {
  Team({
    required this.id,
    required this.name,
    Iterable<Player> members = const [],
  }) : members = List.unmodifiable(members);

  final int id;
  final String name;

  /// May be empty: a group can play without entering names.
  final List<Player> members;

  /// Whose turn it is to act on the team's [turn]th go, counted from 0.
  Player? actorFor(int turn) =>
      members.isEmpty ? null : members[turn % members.length];
}

/// Deals [players] out in order, so team sizes differ by one at most.
List<Team> splitIntoTeams(List<Player> players, int count) => [
  for (var t = 0; t < count; t++)
    Team(
      id: t,
      name: count == 1 ? 'Everyone' : 'Team ${t + 1}',
      members: [for (var i = t; i < players.length; i += count) players[i]],
    ),
];
