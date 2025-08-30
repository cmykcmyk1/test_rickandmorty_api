import 'package:flutter/cupertino.dart';
import 'package:test_rickandmorty_api/domain/favorite_repository.dart';
import 'package:test_rickandmorty_api/presentation/character_grid.dart';

import '../domain/character_data.dart';
import '../domain/character_repository.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({
    super.key,
    required this.characterRepository,
    required this.favoriteRepository,
  });

  final CharacterRepository characterRepository;
  final FavoriteRepository favoriteRepository;

  Future<void> _fetchNextPage() async {
    await characterRepository.fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return CharacterGrid(interface: _MainScreenViewer(this));
  }
}

class _MainScreenViewer implements CharacterGrid_ViewerInterface {
  _MainScreenViewer(this.owner);

  final MainScreen owner;

  @override
  int itemCount() {
    return owner.characterRepository.getCurrentNumCards();
  }

  @override
  CharacterData itemData(int index) {
    return owner.characterRepository.getCharacterDataAt(index);
  }

  @override
  Future<void> Function()? get triggerFetchData => owner._fetchNextPage;

  @override
  CharacterRepository get characterRepository => owner.characterRepository;

  @override
  FavoriteRepository get favoriteRepository => owner.favoriteRepository;
}
