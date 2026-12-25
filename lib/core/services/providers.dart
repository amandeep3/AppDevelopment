/// Wires shared services into Riverpod, so tests can swap any of them.
/// Does not own feature state such as the roster.
library;

import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../models/card_picker.dart';
import '../models/deck.dart';
import '../models/round_timer.dart';
import 'deck_repository.dart';
import 'entitlements.dart';
import 'screen_awake.dart';
import 'settings_store.dart';

final randomProvider = Provider<Random>((ref) => Random());

final clockProvider = Provider<ElapsedClock>((ref) {
  final watch = Stopwatch()..start();
  return () => watch.elapsed;
});

final deckRepositoryProvider = Provider<DeckRepository>(
  (ref) => AssetDeckRepository(rootBundle),
);

final decksProvider = FutureProvider<List<Deck>>(
  (ref) => ref.watch(deckRepositoryProvider).loadAll(),
);

final cardPickersProvider = Provider<CardPickers>(
  (ref) => CardPickers(ref.watch(randomProvider)),
);

final entitlementsProvider = Provider<Entitlements>(
  (ref) => const FakeEntitlements(),
);

final screenAwakeProvider = Provider<ScreenAwake>(
  (ref) => WakelockScreenAwake(),
);

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => PrefsSettingsStore(),
);

/// Opens a stream of accelerometer z readings, in m/s².
final tiltReadingsProvider = Provider<Stream<double> Function()>(
  (ref) =>
      () =>
          accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
              .map((event) => event.z),
);
