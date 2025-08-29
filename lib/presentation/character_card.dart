import 'dart:io';

import 'package:flutter/material.dart';
import 'package:test_rickandmorty_api/domain/character_repository.dart';

class CharacterCard extends StatelessWidget {
  const CharacterCard({
    super.key,
    this.name = '',
    this.description = '',
    this.imageUrl,
    required this.repository
  });

  final String name;
  final String description;
  final String? imageUrl;
  final CharacterRepository repository;

  @override
  Widget build(BuildContext context) {
    late final Image image;
    if (imageUrl == null) {
      image = Image.asset('res/no_avatar.jpeg', width: 200, height: 200);
    }
    else {
      final File? file = repository.getCachedImage(Uri.parse(imageUrl!));
      image = (file != null) ? Image.file(file, width: 200, height: 200)
          : Image.network(imageUrl!, width: 200, height: 200,
      errorBuilder: (context, error, stackTrace) => Image.asset('res/no_avatar.jpeg', width: 200, height: 200));
    }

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