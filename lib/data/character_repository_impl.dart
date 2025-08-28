import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart' as path_provider;

import 'package:test_rickandmorty_api/domain/character_data.dart';

import '../domain/character_repository.dart';

class CharacterRepositoryImpl implements CharacterRepository {
  CharacterRepositoryImpl();

  final List<CharacterData> _chars = List<CharacterData>.empty(growable: true);
  final Map<Id, int> _idToIndex = {};

  int _nextPage = 1;
  bool _fullLoaded = false;

  static const BASE_URL = 'https://rickandmortyapi.com/api';

  static const CACHE_NEXT_PAGE_DAT = 'next_page.dat';

  //void storeCommonPagesInfo();

  @override
  Future<void> fetchNextPage() async {
    final response = await http.get(Uri.parse('$BASE_URL/character?page=$_nextPage'));
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final characters = json['results'] as List<dynamic>;

    if (characters.isEmpty) {
      _fullLoaded = true;
      return;
    }

    ++_nextPage;

    const List<String> random_desc = [
      '1 row',
      '1 row\n2 row\n3 row',
      '1 row\n2 row\n3 row\n4 row\n5 row\n6 row\n7 row\n8 row\n9 row',
    ];

    for (dynamic char in characters) {
      final id = Id(char['id'] as int);
      final name = char['name'] as String;
      final imageUrl = char['image'] as String;

      final String description = random_desc.elementAt(Random().nextInt(3));

      _chars.add(CharacterData(id: id, name: name, imageUrl: imageUrl, description: description));
    }
  }

  @override
  bool hasMorePage() {
    return !_fullLoaded;
  }

  @override
  int getCurrentNumCards() {
    return _chars.length;
  }

  @override
  CharacterData getCharacterDataAt(int i) {
    return _chars.elementAt(i);
  }

  @override
  CharacterData getCharacterData(Id id) {
    final int? i = _idToIndex[id];

    if (i == null) {
      throw 'getCharacterData. No Id $id';
    }

    return _chars.elementAt(i);
  }

}
