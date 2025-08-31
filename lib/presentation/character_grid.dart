import 'dart:io';

import 'package:flutter/material.dart';
import 'package:test_rickandmorty_api/domain/character_data.dart';
import 'package:test_rickandmorty_api/domain/character_repository.dart';
import 'package:test_rickandmorty_api/domain/favorite_repository.dart';
import 'package:test_rickandmorty_api/presentation/character_card.dart';

abstract class CharacterGrid_ViewerInterface {
  CharacterGrid_ViewerInterface(
    this.characterRepository,
    this.favoriteRepository,
    this.triggerFetchData
  );

  int itemCount();
  CharacterData itemData(int index);

  final CharacterRepository characterRepository;
  final FavoriteRepository favoriteRepository;
  final Future<void> Function()? triggerFetchData;
}

class _FetchDataNotifier with ChangeNotifier {
  _FetchDataNotifier(this.triggerFetchData);

  final Future<void> Function() triggerFetchData;
  bool loading = false;

  Future<void> fetch() async {
    if (loading) {
      return;
    }

    loading = true;
    await triggerFetchData();
    loading = false;

    notifyListeners();
  }
}

class CharacterGrid extends StatefulWidget {
  const CharacterGrid({
    super.key,
    required this.interface,
  });

  final CharacterGrid_ViewerInterface interface;

  @override
  State<CharacterGrid> createState() => _CharacterGrid();
}

class _CharacterGrid extends State<CharacterGrid> {
  late final _FetchDataNotifier? fetchDataNotifier;
  final scrollController = ScrollController();
  bool loading = false;

  static final NO_AVATAR = Image.asset('res/no_avatar.jpeg', width: 200, height: 200);

  @override
  void initState() {
    super.initState();

    if (widget.interface.triggerFetchData != null) {
      fetchDataNotifier = _FetchDataNotifier(widget.interface.triggerFetchData!);
      fetchDataNotifier!.fetch();

      scrollController.addListener(() async {
        if (!loading && scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
          setState(() { loading = true; });
          await fetchDataNotifier!.fetch();
          setState(() { loading = false; });
        }
      });
    }
    else {
      fetchDataNotifier = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (fetchDataNotifier != null) {
      return ListenableBuilder(
          listenable: fetchDataNotifier!,
          builder: (context, child) => _buildCardList()
      );
    }

    return _buildCardList();
  }

  Widget _buildCardList() {
    final rows = (widget.interface.itemCount() / 2 + 0.5).toInt() + 1;

    return ListView.builder(
      controller: scrollController,
      itemCount: rows,
      itemBuilder: (context, rowIndex) {
        if (rowIndex == rows - 1) {
          return (loading) ? Center(child: SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                padding: EdgeInsets.all(8),
              )
          )) : Spacer();
        }

        return _buildCardRow(rowIndex);
      },
    );
  }

  Widget _buildCardRow(int rowIndex) {
    final leftIndex = rowIndex * 2;
    final rightIndex = leftIndex + 1;

    return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _buildCard(leftIndex)),

            if (rightIndex < widget.interface.itemCount())
              Expanded(child: _buildCard(rightIndex))
            else
              const Spacer()
          ],
        )
    );
  }

  CharacterCard _buildCard(int index) {
    final CharacterData data = widget.interface.itemData(index);
    late final Image? image;

    if (data.imageUrl == null) {
      image = null;
    }
    else {
      final File? file = widget.interface.characterRepository.getCachedImage(data.imageUrl!);
      image = (file != null) ? _imageFromFile(file, _tryGetImageFromNetwork(data.imageUrl!)) : _imageFromNetwork(data.imageUrl!, _defaultImageErrorBuilder);
    }

    return CharacterCard(
        characterData: data,
        image: image ?? NO_AVATAR,
        favoriteMarked: widget.interface.favoriteRepository.isFavoriteMarked(data.id),
        onFavoriteBtnToggled: (bool checked) {
          final repository = widget.interface.favoriteRepository;
          checked ? repository.mark(data.id) : repository.unmark(data.id);
        });
  }

  static Image _imageFromFile(File file, ImageErrorWidgetBuilder? errorBuilder) {
    return Image.file(file, width: 200, height: 200, errorBuilder: errorBuilder);
  }

  static Image _imageFromNetwork(String url, ImageErrorWidgetBuilder? errorBuilder) {
    return Image.network(url, width: 200, height: 200, errorBuilder: errorBuilder);
  }

  static ImageErrorWidgetBuilder _tryGetImageFromNetwork(String url) => (context, error, stackTrace) => _imageFromNetwork(url, _defaultImageErrorBuilder);

  static Widget _defaultImageErrorBuilder(BuildContext context, Object error, StackTrace? stackTrace) => NO_AVATAR;
}