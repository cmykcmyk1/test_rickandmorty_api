import 'package:flutter/material.dart';
import 'package:test_rickandmorty_api/domain/character_data.dart';

class CharacterCard extends StatefulWidget {
  const CharacterCard({
    super.key,
    required this.characterData,
    required this.image,
    this.favoriteMarked = false,
    this.onFavoriteBtnToggled
  });

  final CharacterData characterData;
  final Image image;
  final bool favoriteMarked;

  final ValueChanged<bool>? onFavoriteBtnToggled;

  @override
  State<CharacterCard> createState() => _CharacterCardState();
}

class _CharacterCardState extends State<CharacterCard> {
  bool favoriteMarked = false;

  @override
  void initState() {
    super.initState();
    favoriteMarked = widget.favoriteMarked;
  }

  @override
  void didUpdateWidget(covariant CharacterCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    setState(() {
      favoriteMarked = widget.favoriteMarked;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      shadowColor: Colors.black,
      child: Padding(
          padding: const EdgeInsetsGeometry.all(20),
          child: _buildCardContent()
      ),
    );
  }

  Widget _buildCardContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        IconButton(
            onPressed: () {
              setState(() {
                favoriteMarked = !favoriteMarked;
                widget.onFavoriteBtnToggled?.call(favoriteMarked);
              });
            },
            icon: Icon(favoriteMarked ? Icons.star : Icons.star_border_outlined),
            color: favoriteMarked ? Colors.yellow : null
        ),
        widget.image,
        Text(
          widget.characterData.name,
          style: TextStyle(fontSize: 14),
        ),
        _buildDescription()
      ],
    );
  }

  Widget _buildDescription() {
    final CharacterDescription desc = widget.characterData.description;
    final List<Widget> rows = List<Widget>.empty(growable: true);

    void checkAndAppendRow(String fieldName, String? fieldValue) {
      if (fieldValue != null) {
        rows.add(Row(
            children: [
              Text(
                fieldName,
                style: TextStyle(fontSize: 10),
              ),
              Expanded(
                  child: Text(
                    fieldValue!,
                    style: TextStyle(fontSize: 10),
                    textAlign: TextAlign.right,
                  )
              )
            ]
        ));
      }
    }

    checkAndAppendRow('Статус:', desc.status);
    checkAndAppendRow('Вид:', desc.species);
    checkAndAppendRow('Тип:', desc.type);
    checkAndAppendRow('Пол:', desc.gender);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: rows
    );
  }
}
