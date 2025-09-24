import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProcurarView extends StatefulWidget {
  const ProcurarView({super.key});

  @override
  State<ProcurarView> createState() => _ProcurarViewState();
}

class _ProcurarViewState extends State<ProcurarView> {
  final TextEditingController _searchController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<dynamic> _movies = [];
  bool _loading = false;

  // 🔑 sua chave da API TMDB
  final String apiKey = "SUA_CHAVE_TMDB"; // substitua pela sua chave

  Future<void> _searchMovies(String query) async {
    if (query.isEmpty) return;

    setState(() {
      _loading = true;
    });

    final url =
        "https://api.themoviedb.org/3/search/movie?api_key=$apiKey&language=pt-BR&query=$query";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        _movies = data["results"];
        _loading = false;
      });
    } else {
      setState(() {
        _movies = [];
        _loading = false;
      });
    }
  }

  Future<void> _addFavorite(Map<String, dynamic> movie) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _firestore
        .collection("users")
        .doc(uid)
        .collection("favorites")
        .doc(movie["id"].toString())
        .set({
      "id": movie["id"].toString(),
      "title": movie["title"],
      "posterPath": movie["poster_path"] != null
          ? "https://image.tmdb.org/t/p/w500${movie["poster_path"]}"
          : null,
      "rating": movie["vote_average"] ?? 0.0,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Procurar Filmes"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Buscar filmes...",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _searchMovies(_searchController.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: _searchMovies,
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _movies.isEmpty
                    ? const Center(child: Text("Nenhum filme encontrado."))
                    : ListView.builder(
                        itemCount: _movies.length,
                        itemBuilder: (context, index) {
                          final movie = _movies[index];

                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            child: ListTile(
                              leading: movie["poster_path"] != null
                                  ? Image.network(
                                      "https://image.tmdb.org/t/p/w200${movie["poster_path"]}",
                                      width: 50,
                                    )
                                  : const Icon(Icons.movie),
                              title: Text(movie["title"] ?? "Sem título"),
                              subtitle: Row(
                                children: [
                                  const Icon(Icons.star,
                                      color: Colors.amber, size: 18),
                                  Text("${movie["vote_average"] ?? 0.0}"),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.favorite,
                                    color: Colors.red),
                                onPressed: () => _addFavorite(movie),
                              ),
                            ),
                          );
                        },
                      ),
          )
        ],
      ),
    );
  }
}
