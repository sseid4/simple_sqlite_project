import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'database_helper.dart';
import 'services/database_service.dart';
import 'providers/person_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the database
  final dbHelper = DatabaseHelper();
  final databaseService = DatabaseService(dbHelper);
  await databaseService.initialize();

  runApp(MyApp(databaseService: databaseService));
}

class MyApp extends StatelessWidget {
  final DatabaseService databaseService;

  const MyApp({super.key, required this.databaseService});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PersonProvider(databaseService)..initialize(),
      child: MaterialApp(
        title: 'SQLite Demo - Clean Architecture',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const MyHomePage(),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _searchIdController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _searchIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SQLite - Clean Architecture'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer<PersonProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Error message display
                if (provider.errorMessage != null)
                  Card(
                    color: Colors.red.shade100,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        provider.errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                // Add Person Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Add New Person',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Name',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _ageController,
                          decoration: const InputDecoration(
                            labelText: 'Age',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _handleInsert,
                          icon: const Icon(Icons.add),
                          label: const Text('Insert Person'),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Search by ID Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Search Person by ID',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchIdController,
                                decoration: const InputDecoration(
                                  labelText: 'Person ID',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: _handleQueryById,
                              icon: const Icon(Icons.search),
                              label: const Text('Search'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Action Buttons
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Actions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _handleQueryAll,
                          icon: const Icon(Icons.list),
                          label: const Text('Query All Persons'),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _handleUpdate,
                          icon: const Icon(Icons.update),
                          label: const Text('Update Person (ID 1)'),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _handleDelete,
                          icon: const Icon(Icons.delete),
                          label: const Text('Delete Last Person'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _handleDeleteAll,
                          icon: const Icon(Icons.delete_forever),
                          label: const Text('Delete All Persons'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Display Persons List
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Persons List',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Total: ${provider.personCount}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        if (provider.persons.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(
                              child: Text('No persons in database'),
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: provider.persons.length,
                            itemBuilder: (context, index) {
                              final person = provider.persons[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  child: Text(person.id.toString()),
                                ),
                                title: Text(person.name),
                                subtitle: Text('Age: ${person.age}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deletePerson(person.id!),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // UI Event Handlers
  void _handleInsert() async {
    final name = _nameController.text.trim();
    final ageText = _ageController.text.trim();

    if (name.isEmpty || ageText.isEmpty) {
      _showMessage('Please enter both name and age');
      return;
    }

    final age = int.tryParse(ageText);
    if (age == null) {
      _showMessage('Please enter a valid age');
      return;
    }

    final provider = context.read<PersonProvider>();
    final success = await provider.addPerson(name, age);

    if (success) {
      _nameController.clear();
      _ageController.clear();
      _showMessage('Person inserted successfully');
    }
  }

  void _handleQueryAll() async {
    final provider = context.read<PersonProvider>();
    await provider.loadAllPersons();

    debugPrint('Query all rows:');
    for (final person in provider.persons) {
      debugPrint(person.toString());
    }

    _showMessage('Loaded ${provider.personCount} persons');
  }

  void _handleQueryById() async {
    final idText = _searchIdController.text.trim();

    if (idText.isEmpty) {
      _showMessage('Please enter an ID to search');
      return;
    }

    final id = int.tryParse(idText);
    if (id == null) {
      _showMessage('Please enter a valid ID');
      return;
    }

    final provider = context.read<PersonProvider>();
    final person = await provider.findPersonById(id);

    if (person != null) {
      debugPrint('Found person: $person');
      _showDialog('Person Found', 'ID: ${person.id}\nName: ${person.name}\nAge: ${person.age}');
    } else {
      _showMessage('No person found with ID $id');
    }
  }

  void _handleUpdate() async {
    final provider = context.read<PersonProvider>();

    // Try to update person with ID 1
    final existingPerson = await provider.findPersonById(1);

    if (existingPerson == null) {
      _showMessage('No person with ID 1 exists to update');
      return;
    }

    final updatedPerson = existingPerson.copyWith(
      name: 'Mary',
      age: 32,
    );

    final success = await provider.updatePerson(updatedPerson);

    if (success) {
      debugPrint('Updated person: $updatedPerson');
      _showMessage('Person updated successfully');
    }
  }

  void _handleDelete() async {
    final provider = context.read<PersonProvider>();

    if (provider.persons.isEmpty) {
      _showMessage('No persons to delete');
      return;
    }

    // Delete the last person in the list
    final lastPerson = provider.persons.last;
    final success = await provider.deletePerson(lastPerson.id!);

    if (success) {
      debugPrint('Deleted person with ID: ${lastPerson.id}');
      _showMessage('Person deleted successfully');
    }
  }

  void _handleDeleteAll() async {
    // Show confirmation dialog
    final confirmed = await _showConfirmDialog(
      'Delete All Persons',
      'Are you sure you want to delete all persons from the database? This action cannot be undone.',
    );

    if (confirmed) {
      final provider = context.read<PersonProvider>();
      final success = await provider.deleteAllPersons();

      if (success) {
        debugPrint('All persons deleted from database');
        _showMessage('All persons deleted successfully');
      }
    }
  }

  void _deletePerson(int id) async {
    final confirmed = await _showConfirmDialog(
      'Delete Person',
      'Are you sure you want to delete this person?',
    );

    if (confirmed) {
      final provider = context.read<PersonProvider>();
      await provider.deletePerson(id);
      _showMessage('Person deleted');
    }
  }

  // Helper methods
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<bool> _showConfirmDialog(String title, String message) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ?? false;
  }
}
