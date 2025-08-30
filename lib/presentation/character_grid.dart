import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:test_rickandmorty_api/domain/character_data.dart';
import 'package:test_rickandmorty_api/domain/character_repository.dart';
import 'package:test_rickandmorty_api/domain/favorite_repository.dart';
import 'package:test_rickandmorty_api/presentation/character_card.dart';

abstract class CharacterGrid_ViewerInterface/* extends ChangeNotifier*/ {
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
  final scrollController = ScrollController();
  bool loading = false;

  @override
  void initState() {
    super.initState();

    if (widget.interface.triggerFetchData != null) {
      widget.interface.triggerFetchData!();

      scrollController.addListener(() async {
        if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200 &&
            !loading/* && hasMorePage*/) {
          setState(() { loading = true; });

          await widget.interface.triggerFetchData!();

          setState(() { loading = false; });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
    late final ImageProvider? image;

    if (data.imageUrl == null) {
      image = null;
    }
    else {
      final File? file = widget.interface.characterRepository.getCachedImage(Uri.parse(data.imageUrl!));
      image = (file != null) ? FileImage(file) : NetworkImage(data.imageUrl!);
    }

    return CharacterCard(characterData: data, image: image, onFavoriteBtnToggled: (bool checked) {
      final repository = widget.interface.favoriteRepository;
      checked ? repository.mark(data.id) : repository.unmark(data.id);
    });
  }
}