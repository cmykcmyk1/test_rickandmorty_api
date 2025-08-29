import 'dart:io';

import 'package:test_rickandmorty_api/domain/character_data.dart';


abstract class CharacterRepository {
  Future<void> fetchData();
  bool anyMoreData();

  int getCurrentNumCards();
  CharacterData getCharacterDataAt(int i);

  CharacterData getCharacterData(Id id);

  File? getCachedImage(Uri imageUrl);
}
