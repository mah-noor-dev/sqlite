import 'package:flutter/material.dart';
import 'db/database_helper.dart';
import 'model/dog.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dog Database',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const DogListScreen(),
    );
  }
}

class DogListScreen extends StatefulWidget {
  const DogListScreen({super.key});

  @override
  State<DogListScreen> createState() => _DogListScreenState();
}

class _DogListScreenState extends State<DogListScreen> {
  late Future<List<Map<String, Object?>>> dogs;

  @override
  void initState() {
    super.initState();
    refreshList();
  }

  void refreshList() {
    setState(() {
      dogs = DatabaseHelper.getDogs();
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openDogForm({Map<String, Object?>? dog}) {
    final nameController = TextEditingController(text: dog?['name']?.toString() ?? '');
    final ageController = TextEditingController(text: dog?['age']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(dog == null ? 'Add Dog' : 'Update Dog'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: ageController, decoration: const InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final age = int.tryParse(ageController.text.trim());

              if (name.isEmpty || age == null) {
                _showSnackBar('Please enter valid data.');
                return;
              }

              if (dog == null) {
                await DatabaseHelper.insertDog({'name': name, 'age': age});
                _showSnackBar('Dog added successfully!');
              } else {
                await DatabaseHelper.updateDog({'name': name, 'age': age}, dog['id'] as int);
                _showSnackBar('Dog updated successfully!');
              }

              Navigator.pop(context);
              refreshList();
            },
            child: Text(dog == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _deleteDog(int id) async {
    await DatabaseHelper.deleteDog(id);
    _showSnackBar('Dog deleted successfully!');
    refreshList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dog Database')),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: dogs,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final data = snapshot.data!;
          if (data.isEmpty) return const Center(child: Text('No dogs added yet.'));
          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final dog = data[index];
              return ListTile(
                title: Text('${dog['name']} (Age: ${dog['age']})'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _openDogForm(dog: dog)),
                    IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteDog(dog['id'] as int)),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _openDogForm(), child: const Icon(Icons.add)),
    );
  }
}
