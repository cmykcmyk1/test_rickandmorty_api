import 'package:flutter/material.dart';

class CharacterCard extends StatelessWidget {
  const CharacterCard({
    super.key,
    this.name = '',
    this.description = '',
    this.imageUrl
  });

  final String name;
  final String description;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final image = (imageUrl != null) ? Image.network(imageUrl!, width: 200, height: 200) : Image.asset('res/no_avatar.jpeg');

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
              image,
              Text(
                name,
                style: TextStyle(fontSize: 14),
              ),
              Text(
                description,
                style: TextStyle(fontSize: 10),
              )
            ],
          )
      ),
    );
  }
}