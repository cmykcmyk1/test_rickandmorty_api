import 'dart:io';
import 'dart:math';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart' as crypto;
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:test_rickandmorty_api/domain/character_data.dart';

class CharacterCache {
  CharacterCache._(
    this._characterJsons,
    this._imagePaths,
    this._lastFetchedPage
  );

  static Future<CharacterCache> create() async {
    final Box<Map<dynamic, dynamic>> characterJsons = await Hive.openBox('character_jsons');
    final Box<String> imagePaths = await Hive.openBox('image_paths');

    final Id lastFetchedPage = await CharacterCache._loadLastFetchedPage();

    return CharacterCache._(characterJsons, imagePaths, lastFetchedPage);
  }

  final Box<Map<dynamic, dynamic>> _characterJsons;
  final Box<String> _imagePaths;

  Id _lastFetchedPage;
  static const _FILENAME_LAST_FETCHED_PAGE = 'last_fetched_page.dat';

  Future<void> storeLastFetchedPage(Id id) async {
    _lastFetchedPage = id;

    final dir = await path_provider.getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_FILENAME_LAST_FETCHED_PAGE');
    file.writeAsString(_lastFetchedPage.toString());
  }

  static Future<Id> _loadLastFetchedPage() async {
    final dir = await path_provider.getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_FILENAME_LAST_FETCHED_PAGE');

    if (! (await file.exists())) {
      return Id(0);
    }

    int i = int.parse(await file.readAsString());
    i = max(0, i);

    return Id(i);
  }

  Id getLastFetchedPage() {
    return _lastFetchedPage;
  }

  Future<void> storeCharacterJson(Id key, Map<String, dynamic> json) async {
    await _characterJsons.put(key.value, json);
  }

  Map<String, dynamic>? getCharacterJson(Id id) {
    final raw = _characterJsons.get(id.value);

    if (raw == null) {
      return null;
    }

    return Map<String, dynamic>.from(raw);
  }

  static const MAX_FETCHED_CHUNK_SIZE = 20;

  List<Map<String, dynamic>> fetchCharacterList({int since = 0}) {
    final res = List<Map<String, dynamic>>.empty(growable: true);
    final border = min(since + MAX_FETCHED_CHUNK_SIZE, _characterJsons.values.length);

    for (int i = since; i < border; ++i) {
      final raw = _characterJsons.values.elementAt(i);
      final json = Map<String, dynamic>.from(raw);
      res.add(json);
    }

    return res;
  }

  Future<void> storeImage(String imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl));

    if (response.statusCode == 200) {
      final savepath = await _availableImageSavePath();
      final file = File(savepath);

      await file.parent.create(recursive: true);
      await file.writeAsBytes(response.bodyBytes);

      await _imagePaths.put(imageUrl.toString(), savepath);
    }
  }

  String? getImageFilePath(Uri imageUrl) {
    return _imagePaths.get(imageUrl.toString());
  }

  static Future<Directory> _imageDir() async {
    final dir = await path_provider.getApplicationDocumentsDirectory();
    return Directory('${dir.path}/images');
  }

  Future<String> _availableImageSavePath() async {
    Directory dir = await _imageDir();

    do {
      final random = Random();
      final randomNumbers = List<int>.generate(32,(index) => random.nextInt(256));
      final hash = crypto.sha1.convert(randomNumbers);

      final filepath = '${dir.path}/$hash.0';
      bool exists = await File(filepath).exists();
      if (!exists) {
        return filepath;
      }
    } while (true);
  }
}
