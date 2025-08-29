import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:test_rickandmorty_api/data/character_repository_impl.dart';
import 'package:test_rickandmorty_api/domain/character_repository.dart';
import 'package:test_rickandmorty_api/presentation/character_grid.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final cache_dir = await getApplicationDocumentsDirectory();
  Hive.init(cache_dir.path);

  runApp(MyApp(repository: await CharacterRepositoryImpl.create()));
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.repository
  });

  final CharacterRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
      ),
      home: MyHomePage(
        title: 'Flutter Demo Home Page',
        repository: repository,
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
    required this.repository
  });

  final String title;

  final CharacterRepository repository;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: CharacterGrid(repository: widget.repository),
      ),
    );
  }
}
