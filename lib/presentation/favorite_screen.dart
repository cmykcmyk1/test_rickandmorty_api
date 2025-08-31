import 'package:flutter/cupertino.dart';
import 'package:test_rickandmorty_api/domain/favorite_repository.dart';
import 'package:test_rickandmorty_api/presentation/character_grid.dart';

import '../domain/character_data.dart';
import '../domain/character_repository.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({
    super.key,
    required this.characterRepository,
    required this.favoriteRepository,
  });

  final CharacterRepository characterRepository;
  final FavoriteRepository favoriteRepository;

  @override
  Widget build(BuildContext context) {
    return CharacterGrid(interface: _FavoriteScreenViewer(this));
  }
}

class _FavoriteScreenViewer implements CharacterGrid_ViewerInterface {
  _FavoriteScreenViewer(this.owner);

  final FavoriteScreen owner;

  @override
  int itemCount() {
    return owner.favoriteRepository.getAllFavorites().length;
  }

  @override
  CharacterData itemData(int index) {
    final id = owner.favoriteRepository.getAllFavorites().elementAt(index);
    return owner.characterRepository.getCharacterData(id);
  }

  @override
  CharacterRepository get characterRepository => owner.characterRepository;

  @override
  FavoriteRepository get favoriteRepository => owner.favoriteRepository;

  @override
  Future<void> Function()? get triggerFetchData => null;
}
