import 'package:flutter/material.dart';
import 'dart:convert'; // ใช้สำหรับแปลงข้อมูล JSON
import 'package:http/http.dart'
    as http; // ตั้งชื่อเล่นเป็น http เพื่อเรียกใช้ง่ายๆ
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PokeAPI Demo',
      theme: ThemeData(
        primarySwatch: Colors.red, // ธีมสีแดงตามสไตล์ Pokemon
        useMaterial3: true,
      ),
      home: const PokemonListScreen(), // กำหนดหน้าแรกเป็น PokemonListScreen
    );
  }
}

//
// 1st Screen: Pokemon List Screen
//
class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  List<dynamic> pokemons = [];

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> getData() async {
    final response = await Uri.parse(
      'https://pokeapi.co/api/v2/pokemon?limit=20',
    );
    try {
      final data = await http.get(response);
      final jsonData = jsonDecode(data.body);
      setState(() {
        pokemons = jsonData['results'];
      });
    } catch (e) {
      print('Error fetching data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ListView.builder(
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PokemonDetailScreen(
                    pokemonName: pokemons[index]['name'],
                    url: pokemons[index]['url'],
                    id: pokemons[index]['url'].toString().split("/")[6],
                  ),
                ),
              ),
              child: Card(
                child: Row(
                  children: [
                    Hero(
                      tag: pokemons[index]['name'],
                      child: Image.network(
                        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${pokemons[index]['url'].toString().split("/")[6]}.png',
                        width: 150,
                        height: 150,
                      ),
                    ),
                    Text(
                      pokemons[index]['name'],
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '\t ID:  ${pokemons[index]['url'].toString().split("/")[6]}',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          },
          itemCount: pokemons.length,
        ),
      ),
    );
  }
}

//
// 2nd Screen: Pokemon Detail Screen
//
class PokemonDetailScreen extends StatefulWidget {
  final String pokemonName;
  final String url;
  final String id;

  const PokemonDetailScreen({
    super.key,
    required this.pokemonName,
    required this.url,
    required this.id,
  });

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.pokemonName)),
      body: Center(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(36),
              child: Text(
                'Details for ${widget.pokemonName}',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            Hero(
              tag: widget.pokemonName,
              child: Image.network(
                'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${widget.id}.png',
                width: 300,
                height: 300,
                fit: BoxFit.contain,
              ),
            ),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "URL:  ",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28),
                  ),
                  TextSpan(
                    text: widget.url,
                    style: TextStyle(
                      color: Colors.blueAccent,
                      fontSize: 22,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () async {
                        final uri = Uri.parse(widget.url);
                        debugPrint(widget.url);
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      },
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'ID: ${widget.id}',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
