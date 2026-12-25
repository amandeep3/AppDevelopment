/// A themed set of word cards. Owns parsing and checking of deck JSON.
/// Does not own file loading, dealing order or whether a deck is unlocked.
library;

class WordCard {
  const WordCard({required this.word, required this.similar});

  final String word;

  /// A close cousin of [word], used by the imposter twist mode.
  final String similar;
}

class Deck {
  Deck({
    required this.id,
    required this.title,
    required this.free,
    required Iterable<WordCard> cards,
  }) : cards = List.unmodifiable(cards) {
    if (this.cards.isEmpty) throw FormatException('Deck "$id" has no cards');
  }

  factory Deck.fromJson(Map<String, dynamic> json) {
    if (json case {
      'id': final String id,
      'title': final String title,
      'free': final bool free,
      'cards': final List<dynamic> cards,
    }) {
      return Deck(
        id: id,
        title: title,
        free: free,
        cards: [for (final card in cards) _parseCard(id, card)],
      );
    }
    throw FormatException('Deck is missing a field: ${json['id']}');
  }

  final String id;
  final String title;
  final bool free;
  final List<WordCard> cards;

  static WordCard _parseCard(String deckId, Object? json) {
    if (json case {'word': final String word, 'similar': final String similar}
        when word.isNotEmpty && similar.isNotEmpty && word != similar) {
      return WordCard(word: word, similar: similar);
    }
    throw FormatException('Bad card in deck "$deckId": $json');
  }
}
