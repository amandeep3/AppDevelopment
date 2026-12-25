import 'package:flutter_test/flutter_test.dart';
import 'package:khel_toli/core/models/roster.dart';
import 'package:khel_toli/core/services/roster_store.dart';

void main() {
  group('Roster', () {
    test('trims names and collapses inner spaces', () {
      expect(Roster().add('  Asha   Rao ').players.single.name, 'Asha Rao');
    });

    test('blocks empty, duplicate and overlong names', () {
      final roster = Roster().add('Asha');
      for (final bad in ['', '   ', 'Asha', ' aSHA ', 'x' * 21]) {
        expect(roster.validateName(bad), isNotNull, reason: '"$bad"');
        expect(() => roster.add(bad), throwsArgumentError);
      }
      expect(roster.validateName('x' * 20), isNull);
    });

    test('rename allows own name but not another player\'s', () {
      final roster = Roster().add('Asha').add('Bilal');
      final id = roster.players.first.id;
      expect(roster.rename(id, 'ASHA').players.first.name, 'ASHA');
      expect(() => roster.rename(id, 'bilal'), throwsArgumentError);
    });

    test('a removed player\'s id is never given to someone new', () {
      var roster = Roster().add('A').add('B');
      final removed = roster.players.last.id;
      roster = roster.remove(removed);
      expect(roster.add('C').players.last.id, isNot(removed));
      final reloaded = decodeRoster(encodeRoster(roster));
      expect(reloaded.add('C').players.last.id, isNot(removed));
    });

    test('players saved by the first version still load', () {
      final old = decodeRoster('[{"id":4,"name":"Asha"}]');
      expect(old.players.single.name, 'Asha');
      expect(old.add('B').players.last.id, 5);
    });

    test('ids stay unique after a removal', () {
      var roster = Roster().add('A').add('B').add('C');
      roster = roster.remove(roster.players[1].id).add('D');
      expect(roster.players.map((p) => p.name), ['A', 'C', 'D']);
      expect(roster.players.map((p) => p.id).toSet().length, 3);
    });
  });

  group('storage format', () {
    test('round trips, including Hindi names', () {
      final roster = Roster().add('Asha').add('आशा');
      expect(decodeRoster(encodeRoster(roster)).players, roster.players);
    });

    test('missing or damaged data gives an empty roster', () {
      for (final bad in [
        null,
        '',
        '{',
        '{}',
        '[1]',
        '[{"id":"x"}]',
        '[null]',
      ]) {
        expect(decodeRoster(bad).players, isEmpty, reason: '$bad');
      }
    });
  });
}
