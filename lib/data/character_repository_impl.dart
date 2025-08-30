import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:test_rickandmorty_api/data/character_cache.dart';

import 'package:test_rickandmorty_api/domain/character_data.dart';
import 'package:test_rickandmorty_api/domain/favorite_repository.dart';

import '../domain/character_repository.dart';

class CharacterRepositoryImpl implements CharacterRepository {
  CharacterRepositoryImpl._(
      this.favoriteRepository,
      this._cache
      ) {
    _nextPage = Id(_cache.getLastFetchedPage().value + 1);
  }

  static Future<CharacterRepositoryImpl> create(FavoriteRepository favoriteRepository) async {
    final cache = await CharacterCache.create();
    return CharacterRepositoryImpl._(favoriteRepository, cache);
  }

  final FavoriteRepository favoriteRepository;

  final CharacterCache _cache;

  final List<CharacterData> _chars = List<CharacterData>.empty(growable: true);
  final Map<Id, int> _idToIndex = {};

  late Id _nextPage;
  bool _fullLoaded = false;

  static const BASE_URL = 'https://rickandmortyapi.com/api';

  //static const CACHE_NEXT_PAGE_DAT = 'next_page.dat';

  //void storeCommonPagesInfo();

  @override
  Future<void> fetchData() async {
    List<dynamic> characters = _cache.fetchCharacterList(since: _chars.length);

    if (characters.isEmpty) {
      try {
        final response = await http.get(Uri.parse('$BASE_URL/character?page=$_nextPage'));

        if (response.statusCode == 200) {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          characters = json['results'] as List<dynamic>;

          _nextPage = Id(_nextPage.value + 1);
          _cache.storeLastFetchedPage(_nextPage);

          for (Map<String, dynamic> character_json in characters) {
            final id = Id(character_json['id'] as int);
            final imageUrl = character_json['image'] as String;

            _cache.storeCharacterJson(id, character_json);
            _cache.storeImage(Uri.parse(imageUrl));
          }
        }
      }
      catch(err) {}
    }

    if (characters.isEmpty) {
      _fullLoaded = true;
      return;
    }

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

      _idToIndex[id] = _chars.length;
      _chars.add(CharacterData(id: id, name: name, imageUrl: imageUrl, description: description));
    }
  }

  @override
  bool anyMoreData() {
    return !_fullLoaded;
  }

  @override
  int getCurrentNumCards() {
    return _chars.length;
  }

  @override
  CharacterData getCharacterDataAt(int i) {
    final data = _chars.elementAt(i);
    return CharacterData(id: data.id, name: data.name, description: data.description, imageUrl: data.imageUrl, favoriteMarked: favoriteRepository.isFavoriteMarked(data.id));
  }

  @override
  CharacterData getCharacterData(Id id) {
    final int? i = _idToIndex[id];

    if (i == null) {
      final Map<String, dynamic>? json = _cache.getCharacterJson(id);

      if (json == null) {
        throw 'getCharacterData. No Id $id';
      }

      final name = json['name'] as String;
      final imageUrl = json['image'] as String;
      return CharacterData(id: id, name: name, description: '', imageUrl: imageUrl, favoriteMarked: favoriteRepository.isFavoriteMarked(id));
    }

    return getCharacterDataAt(i);
  }

  @override
  File? getCachedImage(Uri imageUrl) {
    final String? filepath = _cache.getImageFilePath(imageUrl);

    if (filepath == null) {
      return null;
    }

    return File(filepath);
  }

}
