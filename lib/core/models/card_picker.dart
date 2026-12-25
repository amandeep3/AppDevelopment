/// Deals cards in random order with no repeat until the deck is used up.
/// Does not own which deck is chosen or how a card is shown.
library;

import 'dart:math';

import 'deck.dart';

class CardPicker {
  CardPicker(this._cards, this._random) {
    if (_cards.isEmpty) throw ArgumentError.value(_cards, 'cards', 'Empty');
  }

  final List<WordCard> _cards;
  final Random _random;
  final List<WordCard> _pile = [];
  WordCard? _last;

  WordCard next() {
    if (_pile.isEmpty) _reshuffle();
    return _last = _pile.removeLast();
  }

  void _reshuffle() {
    _pile
      ..addAll(_cards)
      ..shuffle(_random);
    // Stops the last card of one pass from also opening the next.
    if (_pile.length > 1 && identical(_pile.last, _last)) {
      _pile.insert(0, _pile.removeLast());
    }
  }
}

/// Remembers one picker per deck, so cards stay fresh from game to game.
class CardPickers {
  CardPickers(this._random);

  final Random _random;
  final Map<String, CardPicker> _byDeck = {};

  CardPicker forDeck(Deck deck) =>
      _byDeck.putIfAbsent(deck.id, () => CardPicker(deck.cards, _random));
}
