/// Loads the decks bundled with the app. Owns the list of deck files.
/// Does not own dealing cards or unlocking decks.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/deck.dart';

abstract interface class DeckRepository {
  Future<List<Deck>> loadAll();
}

class AssetDeckRepository implements DeckRepository {
  AssetDeckRepository(this._bundle);

  /// File names in the order the decks are listed on screen.
  static const List<String> _files = [
    'bollywood',
    'cricket',
    'street_food',
    'office',
    'shaadi',
    'nineties',
  ];

  final AssetBundle _bundle;

  @override
  Future<List<Deck>> loadAll() => Future.wait(_files.map(_load));

  Future<Deck> _load(String file) async {
    final source = await _bundle.loadString('assets/decks/$file.json');
    return Deck.fromJson(jsonDecode(source) as Map<String, dynamic>);
  }
}
