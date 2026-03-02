import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'models/character.dart';

// Helper to load either network images or local asset images.
Widget buildCharacterImage(String src, {BoxFit fit = BoxFit.cover}) {
  if (src.toLowerCase().startsWith('http')) {
    return Image.network(
      src,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)));
      },
      errorBuilder: (context, error, stack) => Container(color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey)),
    );
  }

  // Treat as local asset path relative to assets/data/
  final assetPath = src.startsWith('assets/') ? src : 'assets/data/$src';
  return Image.asset(
    assetPath,
    fit: fit,
    errorBuilder: (context, error, stack) => Container(color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey)),
  );
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HoYoverse Team Generator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Character> allCharacters = [];
  List<Character> team = [];
  String selectedGame = 'Tous les jeux'; // Valeur par défaut

  final List<String> games = [
    'Tous les jeux',
    'Genshin Impact',
    'Honkai Star Rail',
    'Zenless Zone Zero',
  ];

  @override
  void initState() {
    super.initState();
    loadCharacters();
  }

  Future<void> loadCharacters() async {
    final String jsonString = await rootBundle.loadString('assets/data/characters.json');
    final List<dynamic> jsonList = json.decode(jsonString);
    setState(() {
      allCharacters = jsonList.map((json) => Character.fromJson(json)).toList();
    });
  }

  int getTeamSize(String game) {
    if (game == 'Zenless Zone Zero') return 3;
    if (game == 'Tous les jeux') return 5; // Valeur par défaut quand tout est mélangé
    return 4; // Genshin et HSR
  }

  void generateTeam() {
    List<Character> availableCharacters = allCharacters;

    if (selectedGame != 'Tous les jeux') {
      availableCharacters = allCharacters.where((c) => c.game == selectedGame).toList();
    }

    if (availableCharacters.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pas assez de personnages pour ce jeu ! Ajoutes-en plus dans le JSON.')),
      );
      return;
    }

    final random = Random();
    final shuffled = List<Character>.from(availableCharacters)..shuffle(random);
    final int teamSize = getTeamSize(selectedGame);

    setState(() {
      team = shuffled.take(teamSize).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Générateur d\'Équipe HoYoverse'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Dropdown pour choisir le jeu
            DropdownButton<String>(
              value: selectedGame,
              isExpanded: true,
              icon: const Icon(Icons.arrow_downward),
              elevation: 16,
              style: const TextStyle(color: Colors.deepPurple, fontSize: 18),
              underline: Container(height: 2, color: Colors.deepPurple),
              onChanged: (String? newValue) {
                setState(() {
                  selectedGame = newValue!;
                  team = []; // Réinitialise l'équipe affichée
                });
              },
              items: games.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: generateTeam,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: Text('Générer une équipe${selectedGame == 'Tous les jeux' ? ' de 5' : selectedGame == 'Zenless Zone Zero' ? ' de 3' : ' de 4'}'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                List<Character> availableCharacters = allCharacters;
                if (selectedGame != 'Tous les jeux') {
                  availableCharacters = allCharacters.where((c) => c.game == selectedGame).toList();
                }
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AllCharactersPage(
                      characters: availableCharacters,
                      title: selectedGame,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                backgroundColor: Colors.grey[200],
                foregroundColor: Colors.black,
              ),
              child: const Text('Voir tous les persos'),
            ),
            const SizedBox(height: 20),
            team.isEmpty
                ? const Expanded(
                    child: Center(
                      child: Text(
                        'Choisis un jeu et appuie sur Générer !',
                        style: TextStyle(fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : Expanded(
                    child: ListView.builder(
                      itemCount: team.length,
                      itemBuilder: (context, index) {
                        final char = team[index];
                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: ClipRect(
                              child: SizedBox(
                                width: 100,
                                height: 100,
                                child: buildCharacterImage(char.image),
                              ),
                            ),
                            title: Text(char.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            subtitle: Text('${char.game}\n${char.role}'),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}


// CharacterCard widget as requested
class CharacterCard extends StatelessWidget {
  final Character character;
  final VoidCallback? onTap;

  const CharacterCard({super.key, required this.character, this.onTap});

  String _assetPath(String src) {
    return src.startsWith('assets/') ? src : 'assets/data/$src';
  }

  @override
  Widget build(BuildContext context) {
    final asset = _assetPath(character.image);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ??
            () {
              // default behavior: print tap
              // ignore: avoid_print
              print('Tapped on ${character.name}');
            },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image - takes ~75% of card height via Expanded
            Expanded(
              flex: 7,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => Container(color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey)),
                ),
              ),
            ),
            // Title & role area
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      character.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      character.role,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// AllCharactersPage with GridView.builder (2 columns on mobile, adaptive on larger screens)
class AllCharactersPage extends StatelessWidget {
  final List<Character> characters;
  final String title;

  const AllCharactersPage({super.key, required this.characters, required this.title});

  int _calculateCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1000) return 5;
    if (width >= 800) return 4;
    if (width >= 600) return 3;
    return 2; // mobile default
  }

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = _calculateCrossAxisCount(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title == 'Tous les jeux' ? 'Tous les personnages' : 'Personnages — $title'),
        backgroundColor: Colors.deepPurple,
      ),
      body: characters.isEmpty
          ? const Center(child: Text('Aucun personnage pour ce jeu.'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                itemCount: characters.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.7, // taller cards: image dominant
                ),
                itemBuilder: (context, index) {
                  final char = characters[index];
                  return CharacterCard(
                    character: char,
                    onTap: () {
                      // temporary onTap
                      // ignore: avoid_print
                      print('Tapped on ${char.name}');
                    },
                  );
                },
              ),
            ),
    );
  }
}