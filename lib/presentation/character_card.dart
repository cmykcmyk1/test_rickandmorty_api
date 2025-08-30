import 'dart:io';

import 'package:flutter/material.dart';
import 'package:test_rickandmorty_api/domain/character_data.dart';

class CharacterCard extends StatefulWidget {
  const CharacterCard({
    super.key,
    required this.characterData,
    this.image,
    this.onFavoriteBtnToggled
  });

  final CharacterData characterData;
  final ImageProvider<Object>? image;

  final ValueChanged<bool>? onFavoriteBtnToggled;

  @override
  State<CharacterCard> createState() => _CharacterCardState();
}

class _CharacterCardState extends State<CharacterCard> {
  bool favoriteChecked = false;

  static final NO_AVATAR = Image.asset('res/no_avatar.jpeg', width: 200, height: 200);

  @override
  Widget build(BuildContext context) {
    final Image image = (widget.image == null) ? NO_AVATAR : Image(image: widget.image!, width: 200, height: 200,
        errorBuilder: (context, error, stackTrace) => NO_AVATAR);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      shadowColor: Colors.black,
      child: Padding(
          padding: const EdgeInsetsGeometry.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              IconButton(
                  onPressed: () {
                    setState(() {
                      favoriteChecked = !favoriteChecked;
                      widget.onFavoriteBtnToggled?.call(favoriteChecked);
                    });
                  },
                  icon: Icon(favoriteChecked ? Icons.star : Icons.star_border_outlined),
                  color: favoriteChecked ? Colors.yellow : null
              ),
              image,
              Text(
                widget.characterData.name,
                style: TextStyle(fontSize: 14),
              ),
              Text(
                widget.characterData.description,
                style: TextStyle(fontSize: 10),
              )
            ],
          )
      ),
    );
  }
}
