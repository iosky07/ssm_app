import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Birdle CRUD',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const BirdCrudPage(),
    );
  }
}

class Bird {
  final int id;
  final String name;
  final String description;

  Bird({
    required this.id,
    required this.name,
    required this.description,
  });

  Bird copyWith({
    int? id,
    String? name,
    String? description,
  }) {
    return Bird(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }
}

class BirdCrudPage extends StatefulWidget {
  const BirdCrudPage({super.key});

  @override
  State<BirdCrudPage> createState() => _BirdCrudPageState();
}

class _BirdCrudPageState extends State<BirdCrudPage> {
  final List<Bird> _birds = [];
  int _nextId = 1;

  Future<void> _showBirdForm({Bird? existing}) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final descriptionController =
        TextEditingController(text: existing?.description ?? '');

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            top: 16,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'Add Bird' : 'Edit Bird',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(false);
                      },
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        if (formKey.currentState?.validate() ?? false) {
                          Navigator.of(context).pop(true);
                        }
                      },
                      child: Text(existing == null ? 'Create' : 'Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result == true) {
      final name = nameController.text.trim();
      final description = descriptionController.text.trim();

      setState(() {
        if (existing == null) {
          // Create
          _birds.add(
            Bird(
              id: _nextId++,
              name: name,
              description: description,
            ),
          );
        } else {
          // Update
          final index = _birds.indexWhere((b) => b.id == existing.id);
          if (index != -1) {
            _birds[index] = existing.copyWith(
              name: name,
              description: description,
            );
          }
        }
      });
    }
  }

  void _deleteBird(Bird bird) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete bird'),
          content: Text('Are you sure you want to delete "${bird.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              onPressed: () {
                setState(() {
                  _birds.removeWhere((b) => b.id == bird.id);
                });
                Navigator.of(context).pop();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Birdle CRUD'),
      ),
      body: _birds.isEmpty
          ? const Center(
              child: Text('No birds yet. Tap + to add one.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              itemCount: _birds.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final bird = _birds[index];
                return Card(
                  elevation: 0,
                  color: Theme.of(context).colorScheme.surface,
                  child: ListTile(
                    title: Text(bird.name),
                    subtitle: bird.description.isEmpty
                        ? null
                        : Text(
                            bird.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                    leading: CircleAvatar(
                      child: Text(bird.id.toString()),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Edit',
                          onPressed: () => _showBirdForm(existing: bird),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Delete',
                          onPressed: () => _deleteBird(bird),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBirdForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

