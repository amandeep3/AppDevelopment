/// Holds the live roster and saves every change.
/// Does not own naming rules (Roster) or the storage format (RosterStore).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/roster.dart';
import '../../core/services/roster_store.dart';

final rosterStoreProvider = Provider<RosterStore>((ref) => PrefsRosterStore());

final rosterProvider = AsyncNotifierProvider<RosterController, Roster>(
  RosterController.new,
);

class RosterController extends AsyncNotifier<Roster> {
  @override
  Future<Roster> build() => ref.watch(rosterStoreProvider).load();

  Future<void> add(String name) => _update((r) => r.add(name));

  Future<void> rename(int id, String name) =>
      _update((r) => r.rename(id, name));

  Future<void> remove(int id) => _update((r) => r.remove(id));

  Future<void> _update(Roster Function(Roster) change) async {
    final next = change(await future);
    state = AsyncData(next);
    await ref.read(rosterStoreProvider).save(next);
  }
}
