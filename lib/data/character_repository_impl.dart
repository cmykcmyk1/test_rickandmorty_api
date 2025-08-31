import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:test_rickandmorty_api/data/character_cache.dart';
import 'package:test_rickandmorty_api/domain/character_data.dart';

import '../domain/character_repository.dart';

class CharacterRepositoryImpl implements CharacterRepository {
  CharacterRepositoryImpl._(this._cache) {
    _nextPage = Id(_cache.getLastFetchedPage().value + 1);
  }

  static Future<CharacterRepositoryImpl> create() async {
    final cache = await CharacterCache.create();
    return CharacterRepositoryImpl._(cache);
  }

  final CharacterCache _cache;

  final List<CharacterData> _chars = List<CharacterData>.empty(growable: true);
  final Map<Id, int> _idToIndex = {};

  late Id _nextPage;

  static const BASE_URL = 'https://rickandmortyapi.com/api';

  @override
  Future<void> fetchData() async {
    List<dynamic> characterJsons = _cache.fetchCharacterList(since: _chars.length);

    if (characterJsons.isEmpty) {
      try {
        characterJsons = await _downloadPage('$BASE_URL/character?page=$_nextPage');
        await _storeCachePage(characterJsons);

        _nextPage = Id(_nextPage.value + 1);
        _cache.storeLastFetchedPage(_nextPage);
      }
      catch(err) {}
    }

    if (characterJsons.isEmpty) {
      return;
    }

    _loadCachePage(characterJsons);
  }

  Future<List<dynamic>> _downloadPage(String url) async {
    final response = await http.get(Uri.parse(url));
    List<dynamic> characters = List<dynamic>.empty();

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      characters = json['results'] as List<dynamic>;
    }

    return characters;
  }

  Future<void> _storeCachePage(List<dynamic> characterJsons) async {
    for (Map<String, dynamic> json in characterJsons) {
      final id = Id(json['id'] as int);
      final imageUrl = json['image'] as String;

      await _cache.storeCharacterJson(id, json);
      _cache.storeImage(imageUrl);
    }
  }

  void _loadCachePage(List<dynamic> characterJsons) {
    for (Map<String, dynamic> json in characterJsons) {
      final CharacterData data = _parseCharacterJson(json);

      _idToIndex[data.id] = _chars.length;
      _chars.add(data);
    }
  }

  CharacterData _parseCharacterJson(Map<String, dynamic> json) {
    final id = Id(json['id'] as int);
    final name = json['name'] as String;
    final imageUrl = json['image'] as String;

    final status = json['status'].toString();
    final species = json['species'].toString();
    final type = json['type'].toString();
    final gender = json['gender'].toString();

    final description = CharacterDescription(
      status: status.isNotEmpty ? status : null,
      species: species.isNotEmpty ? species : null,
      type: type.isNotEmpty ? type : null,
      gender: gender.isNotEmpty ? gender : null,
    );

    return CharacterData(id: id, name: name, description: description, imageUrl: imageUrl);
  }

  @override
  int getCurrentNumCards() {
    return _chars.length;
  }

  @override
  CharacterData getCharacterDataAt(int i) {
    final data = _chars.elementAt(i);
    return CharacterData(id: data.id, name: data.name, description: data.description, imageUrl: data.imageUrl);
  }

  @override
  CharacterData getCharacterData(Id id) {
    final int? i = _idToIndex[id];

    if (i == null) {
      final Map<String, dynamic>? json = _cache.getCharacterJson(id);

      if (json == null) {
        throw 'getCharacterData. No Id $id';
      }

      return _parseCharacterJson(json);
    }

    return getCharacterDataAt(i);
  }

  @override
  File? getCachedImage(String imageUrl) {
    final String? filepath = _cache.getImageFilePath(Uri.parse(imageUrl));

    if (filepath == null) {
      return null;
    }

    return File(filepath);
  }

}
