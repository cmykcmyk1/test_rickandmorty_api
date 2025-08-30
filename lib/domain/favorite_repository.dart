import 'character_data.dart';

abstract class FavoriteRepository {
  List<Id> getAllFavorites();

  bool isFavoriteMarked(Id id);

  void mark(Id id);
  void unmark(Id id);
}