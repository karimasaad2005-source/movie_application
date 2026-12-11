import 'package:flutter/material.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<String> _results = [];
  bool _isLoading = false;
  bool _isEmpty = true;

  Future<void> searchMovies(String query) async {
    if (query.isEmpty) {
      setState(() {
        _isEmpty = true;
        _results = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _isEmpty = false;
    });

    await Future.delayed(const Duration(seconds: 1)); // simulate API


    final allMovies = [
      "Doctor Strange",
      "Spider-Man",
      "Iron Man",
      "Thor",
      "The Batman",
      "Fast & Furious",
    ];

    final filtered = allMovies
        .where((movie) => movie.toLowerCase().contains(query.toLowerCase()))
        .toList();

    setState(() {
      _results = filtered;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (value) {
                    searchMovies(value);
                  },
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search, color: Colors.white),
                    hintText: "Search",
                    hintStyle: TextStyle(color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Content Logic
              Expanded(
                child: _isLoading
                    ? const Center(
                  child: CircularProgressIndicator(color: Colors.amber),
                )
                    : _isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image(
                        image: AssetImage("assets/images/search logo.png"),
                        width: 124,height: 124,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "No Search Yet",
                        style: TextStyle(
                            color: Colors.white60, fontSize: 16),
                      )
                    ],
                  ),
                )
                    : _results.isEmpty
                    ? const Center(
                  child: Text(
                    "No results found",
                    style: TextStyle(
                        color: Colors.white60, fontSize: 16),
                  ),
                )
                    : ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.grey[850],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _results[index],
                        style: const TextStyle(
                            color: Colors.white, fontSize: 18),
                      ),
                    );
                  },
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}