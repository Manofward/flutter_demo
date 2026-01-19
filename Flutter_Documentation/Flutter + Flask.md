Perfect — this is a great “mini full-stack demo” idea:
You’ll build a **Swagger-documented REST API** (with Flask + Swagger) and a **Flutter app** that consumes that API.
We’ll keep it simple, fully documented, and general-purpose — you can easily expand it later.

---

# 🧭 Minimal Flask + Swagger + Flutter Example

---

## ⚙️ PART 1 — Minimal Flask API with Swagger

### 🧩 Objective

We’ll create a simple Flask API that:

* Returns a list of pets (`GET /api/pets`)
* Lets you add a new pet (`POST /api/pets`)
* Exposes a **Swagger UI** documentation page at `/apidocs`

---

### 1️⃣ Install Dependencies

```bash
pip install flask flask-restx flask-cors
```

> `flask-restx` gives you both API and Swagger UI automatically.

---

### 2️⃣ Create `app.py`

```python
from flask import Flask
from flask_restx import Api, Resource, fields
from flask_cors import CORS

app = Flask(__name__)
CORS(app)  # Allow Flutter access

api = Api(app,
          version='1.0',
          title='Petstore API',
          description='A simple demo API for Flutter integration',
          doc='/apidocs')  # Swagger UI available here

ns = api.namespace('api', description='Pet operations')

# Data model for Swagger documentation
pet_model = api.model('Pet', {
    'id': fields.Integer(readOnly=True, description='Pet ID'),
    'name': fields.String(required=True, description='Pet name')
})

# In-memory store
pets = [
    {'id': 1, 'name': 'Dog'},
    {'id': 2, 'name': 'Cat'},
]

@ns.route('/pets')
class PetList(Resource):
    @ns.marshal_list_with(pet_model)
    def get(self):
        """List all pets"""
        return pets

    @ns.expect(pet_model)
    @ns.marshal_with(pet_model, code=201)
    def post(self):
        """Add a new pet"""
        new_pet = api.payload
        new_pet['id'] = len(pets) + 1
        pets.append(new_pet)
        return new_pet, 201

if __name__ == '__main__':
    app.run(debug=True)
```

---

### 3️⃣ Run the API

```bash
python app.py
```

Visit:

* Swagger UI → [http://127.0.0.1:5000/apidocs](http://127.0.0.1:5000/apidocs)
* GET endpoint → [http://127.0.0.1:5000/api/pets](http://127.0.0.1:5000/api/pets)

✅ You now have a working Swagger-documented REST API.

---

## 🦋 PART 2 — Flutter App that Consumes Swagger (Petstore-like)

Now let’s build a **Flutter app** that calls this Flask API (or even the official Swagger Petstore at [https://petstore.swagger.io](https://petstore.swagger.io)).

---

### 1️⃣ Create a Flutter Project

```bash
flutter create petstore_client
cd petstore_client
```

### 2️⃣ Add Dependencies

In `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0
```

Then:

```bash
flutter pub get
```

---

### 3️⃣ Replace `lib/main.dart` with this:

```dart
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
```

---

### 4️⃣ Run Flutter

* Start your Flask API:

  ```bash
  python app.py
  ```
* Run Flutter:

  ```bash
  flutter run
  ```

On emulator: keep `http://10.0.2.2:5000`
On physical device: use your PC’s local IP, e.g. `http://192.168.x.x:5000`.

You’ll see your list of pets, and can add new ones.

---

## 🌍 BONUS — Using the Official Swagger Petstore API

If you just want to test against the **live Swagger Petstore**, replace:

```dart
final String baseUrl = 'https://petstore.swagger.io/v2';
```

And in `fetchPets()` use:

```dart
final res = await http.get(Uri.parse('$baseUrl/pet/findByStatus?status=available'));
```

That’ll show real pet data from the public Swagger API.

---

## 📘 Summary

| Component             | Purpose                    | URL / File                                                       |
| --------------------- | -------------------------- | ---------------------------------------------------------------- |
| Flask                 | Backend API + Swagger docs | `/apidocs`, `/api/pets`                                          |
| Flutter               | Mobile frontend            | `lib/main.dart`                                                  |
| Swagger UI            | API explorer & docs        | [http://127.0.0.1:5000/apidocs](http://127.0.0.1:5000/apidocs)   |
| Optional external API | Public Petstore            | [https://petstore.swagger.io/v2](https://petstore.swagger.io/v2) |

---

## ✅ Result

You now have a complete, minimal **Swagger + Flask REST API** and a **Flutter mobile client** that:

* Fetches JSON data via REST
* Displays it in a list
* Posts new data
* Works with **either your local API** or the **Swagger Petstore demo**
