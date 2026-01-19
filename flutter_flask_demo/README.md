# flutter_flask_demo

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
___

# 🐍 Using a Python Flask + Swagger Backend with Flutter

This guide walks you through creating a **Python Flask REST API** (with Swagger documentation) and connecting it to a **Flutter** frontend.

---

## 📦 Prerequisites

Before getting started, ensure you have the following installed:

- [Python 3.9+](https://www.python.org/downloads/)
- [pip](https://pip.pypa.io/en/stable/installation/)
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Visual Studio Code](https://code.visualstudio.com/) or your preferred IDE
- [Postman](https://www.postman.com/) *(optional, for testing API endpoints)*

---

## 🧱 1. Set Up the Flask + Swagger Backend

### 1.1 Create a new Flask project

```bash
mkdir flask_backend
cd flask_backend
python -m venv venv
source venv/bin/activate   # On Windows: venv\Scripts\activate
pip install flask flasgger flask-cors
```

1.2 Create a basic Flask app

Create a file named app.py:

```python
from flask import Flask, jsonify, request
from flasgger import Swagger
from flask_cors import CORS

app = Flask(__name__)
CORS(app)  # Enable CORS so Flutter can call the API

swagger = Swagger(app)

@app.route('/api/hello', methods=['GET'])
def hello_world():
    """
    A simple Hello World endpoint.
    ---
    responses:
      200:
        description: Returns a simple greeting message
        examples:
          application/json: {"message": "Hello from Flask!"}
    """
    return jsonify({"message": "Hello from Flask!"})

@app.route('/api/add', methods=['POST'])
def add_numbers():
    """
    Add two numbers.
    ---
    parameters:
      - name: body
        in: body
        required: true
        schema:
          type: object
          properties:
            a:
              type: number
            b:
              type: number
          example:
            a: 10
            b: 20
    responses:
      200:
        description: The result of the addition
        examples:
          application/json: {"result": 30}
    """
    data = request.get_json()
    a = data.get('a', 0)
    b = data.get('b', 0)
    return jsonify({"result": a + b})

if __name__ == '__main__':
    app.run(debug=True)
```

then run the flask server with **python app.py**

The backend should now be running on:

🌐 http://127.0.0.1:5000
and the swagger api docs on:
http://127.0.0.1:5000/apidocs

## editing the flutter project to connect to the endpoints of the flask program

1. open the *pubspec.yaml* and add the *http* package under dependency.
```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0
```

2. after that open the *lib/main.dart* file and add the following code:
```dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter + Flask Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String message = "";
  int result = 0;

  Future<void> fetchHello() async {
    final response = await http.get(Uri.parse('http://127.0.0.1:5000/api/hello'));
    if (response.statusCode == 200) {
      setState(() {
        message = json.decode(response.body)['message'];
      });
    } else {
      setState(() {
        message = 'Failed to load message.';
      });
    }
  }

  Future<void> addNumbers(int a, int b) async {
    final response = await http.post(
      Uri.parse('http://127.0.0.1:5000/api/add'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'a': a, 'b': b}),
    );

    if (response.statusCode == 200) {
      setState(() {
        result = json.decode(response.body)['result'];
      });
    } else {
      setState(() {
        result = -1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flask + Flutter Example')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(message.isEmpty ? 'Press the button below!' : message,
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: fetchHello,
                child: const Text('Fetch Greeting'),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => addNumbers(10, 20),
                child: const Text('Add Numbers (10 + 20)'),
              ),
              const SizedBox(height: 20),
              Text('Result: $result', style: const TextStyle(fontSize: 18)),
            ],
          ),
        ),
      ),
    );
  }
}
```

> IF you want to test it on a real android device you need to add the real ip of the pc to ensure that both are on the same network!

