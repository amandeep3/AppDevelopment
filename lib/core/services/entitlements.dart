/// Decides which decks this phone may play. Owns no purchase flow yet.
library;

import '../models/deck.dart';

abstract interface class Entitlements {
  bool canPlay(Deck deck);
}

/// Stand-in until real purchases exist: only free decks are open.
class FakeEntitlements implements Entitlements {
  const FakeEntitlements();

  @override
  bool canPlay(Deck deck) => deck.free;
}
