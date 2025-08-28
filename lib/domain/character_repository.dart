import 'package:test_rickandmorty_api/domain/character_data.dart';


abstract class CharacterRepository {
  Future<void> fetchNextPage();
  bool hasMorePage();

  int getCurrentNumCards();
  CharacterData getCharacterDataAt(int i);

  CharacterData getCharacterData(Id id);
}
