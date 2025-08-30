import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:test_rickandmorty_api/data/character_repository_impl.dart';
import 'package:test_rickandmorty_api/domain/character_data.dart';
import 'package:test_rickandmorty_api/domain/character_repository.dart';
import 'package:test_rickandmorty_api/domain/favorite_repository.dart';
import 'package:test_rickandmorty_api/presentation/character_grid.dart';
import 'package:test_rickandmorty_api/presentation/favorite_screen.dart';
import 'package:test_rickandmorty_api/presentation/main_screen.dart';

import 'data/favorite_repository_impl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final cache_dir = await getApplicationDocumentsDirectory();
  Hive.init(cache_dir.path);
  Hive.registerAdapter(IdAdapter());

  final favoriteRepository = await FavoriteRepositoryImpl.create();
  final characterRepository = await CharacterRepositoryImpl.create(favoriteRepository);
  runApp(MyApp(characterRepository: characterRepository, favoriteRepository: favoriteRepository));
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.characterRepository,
    required this.favoriteRepository
  });

  final CharacterRepository characterRepository;
  final FavoriteRepository favoriteRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
      ),
      home: MyHomePage(
        title: 'Flutter Demo Home Page',
        characterRepository: characterRepository,
        favoriteRepository: favoriteRepository,
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
    required this.characterRepository,
    required this.favoriteRepository
  });

  final String title;

  final CharacterRepository characterRepository;
  final FavoriteRepository favoriteRepository;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final pageController = PageController();
  int currentIndex = 0;

  late final pages = <Widget>[
    MainScreen(characterRepository: widget.characterRepository, favoriteRepository: widget.favoriteRepository),
    FavoriteScreen(characterRepository: widget.characterRepository, favoriteRepository: widget.favoriteRepository)
  ];

  void onItemTapped(int index) {
    pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      backgroundColor: Colors.white.withValues(alpha: 0.8),
      body: PageView(
          controller: pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: pages,
          onPageChanged: (index) => setState(() {
            currentIndex = index;
          })
      ),
      bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onItemTapped,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Избранное')
          ]
      ),
    );
  }
}
