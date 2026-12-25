/// Holds one game's live settings and saves every change.
/// Does not own the options or their valid ranges (see GameSettings).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_settings.dart';
import 'providers.dart';

abstract class GameSettingsController<T extends GameSettings>
    extends AsyncNotifier<T> {
  /// Names the storage entry. Must not change once released.
  String get game;

  /// Builds settings from saved data, or the defaults when given null.
  T parse(Map<String, dynamic>? json);

  @override
  Future<T> build() async =>
      parse(await ref.watch(settingsStoreProvider).load(game));

  Future<void> change(void Function(T settings) edit) async {
    final next = parse((await future).toJson());
    edit(next);
    state = AsyncData(next);
    await ref.read(settingsStoreProvider).save(game, next.toJson());
  }
}
