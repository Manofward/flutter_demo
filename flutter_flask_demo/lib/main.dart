import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(const PetApp());

class PetApp extends StatelessWidget {
  const PetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter + Swagger Petstore',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const PetListPage(),
    );
  }
}

class PetListPage extends StatefulWidget {
  const PetListPage({super.key});

  @override
  State<PetListPage> createState() => _PetListPageState();
}

class _PetListPageState extends State<PetListPage> {
  final String baseUrl = 'http://10.0.2.2:5000/api'; // for local Flask
  // For Swagger Petstore public API:
  // final String baseUrl = 'https://petstore.swagger.io/v2';

  List<dynamic> _pets = [];
  bool _loading = false;
  final _controller = TextEditingController();

  Future<void> fetchPets() async {
    setState(() => _loading = true);
    final res = await http.get(Uri.parse('$baseUrl/pets'));
    if (res.statusCode == 200) {
      setState(() {
        _pets = jsonDecode(res.body);
        _loading = false;
      });
    } else {
      setState(() {
        _pets = [];
        _loading = false;
      });
    }
  }

  Future<void> addPet(String name) async {
    final body = jsonEncode({'name': name});
    final res = await http.post(
      Uri.parse('$baseUrl/pets'),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    if (res.statusCode == 201) {
      fetchPets();
      _controller.clear();
    }
  }

  @override
  void initState() {
    super.initState();
    fetchPets();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Swagger Petstore Example')),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _pets.length,
                    itemBuilder: (context, index) {
                      final pet = _pets[index];
                      return ListTile(
                        leading: CircleAvatar(child: Text(pet['id'].toString())),
                        title: Text(pet['name']),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'New Pet Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => addPet(_controller.text),
                  child: const Text('Add'),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}