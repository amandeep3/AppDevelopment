/// One person in the roster. Owns identity and name.
/// Does not own scores or validation (see Roster).
library;

class Player {
  const Player({required this.id, required this.name});

  final int id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is Player && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'Player($id, $name)';
}
