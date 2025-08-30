import 'package:hive/hive.dart';
import 'package:test_rickandmorty_api/domain/character_data.dart';
import 'package:test_rickandmorty_api/domain/favorite_repository.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  FavoriteRepositoryImpl._(this._cache);
  
  static Future<FavoriteRepositoryImpl> create() async {
    final Box<Id> cache = await Hive.openBox('favorites');
    return FavoriteRepositoryImpl._(cache);
  }
  
  final Box<Id> _cache;

  @override
  List<Id> getAllFavorites() {
    return List.from(_cache.toMap().values);
  }

  @override
  bool isFavoriteMarked(Id id) {
    return _cache.containsKey(id.value);
  }

  @override
  void mark(Id id) {
    _cache.put(id.value, id);
  }
  
  @override
  void unmark(Id id) {
    _cache.delete(id.value);
  }
}