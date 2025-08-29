import 'package:flutter/cupertino.dart';
import 'package:test_rickandmorty_api/domain/character_data.dart';
import 'package:test_rickandmorty_api/domain/character_repository.dart';
import 'package:test_rickandmorty_api/presentation/character_card.dart';

class CharacterGrid extends StatefulWidget {
  const CharacterGrid({
    super.key,
    required this.repository
  });

  final CharacterRepository repository;

  @override
  State<CharacterGrid> createState() => _CharacterGrid();
}

class _CharacterGrid extends State<CharacterGrid> {
  final scrollController = ScrollController();
  late final CharacterRepository repository;

  bool loading = false;
  bool hasMorePage = true;

  @override
  void initState() {
    super.initState();
    repository = widget.repository;

    fetchNextPage();

    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200 &&
          !loading && hasMorePage) {
        fetchNextPage();
      }
    });
  }

  void fetchNextPage() async {
    setState(() => loading = true);

    await repository.fetchData();

    setState(() {
      loading = false;
      hasMorePage = repository.anyMoreData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8
            ),
            controller: scrollController,
            itemCount: repository.getCurrentNumCards(),
            itemBuilder: (context, index) {
              final CharacterData data = repository.getCharacterDataAt(index);
              return CharacterCard(name: data.name, description: data.description, imageUrl: data.imageUrl, repository: repository);
            },
          ),
        )
    );
  }
}