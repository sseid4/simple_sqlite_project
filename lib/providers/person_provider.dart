import 'package:flutter/foundation.dart';
import '../models/person_model.dart';
import '../services/database_service.dart';

/// State management class that handles UI events and manages application state
/// This separates UI logic from database operations
class PersonProvider extends ChangeNotifier {
  final DatabaseService _databaseService;

  List<Person> _persons = [];
  bool _isLoading = false;
  String? _errorMessage;

  PersonProvider(this._databaseService);

  // Getters
  List<Person> get persons => _persons;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get personCount => _persons.length;

  /// Initialize the provider by loading all persons
  Future<void> initialize() async {
    await loadAllPersons();
  }

  /// Load all persons from the database
  Future<void> loadAllPersons() async {
    _setLoading(true);
    _clearError();

    try {
      _persons = await _databaseService.getAllPersons();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load persons: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Add a new person
  Future<bool> addPerson(String name, int age) async {
    _setLoading(true);
    _clearError();

    try {
      final person = Person(name: name, age: age);
      final id = await _databaseService.insertPerson(person);
      
      if (id > 0) {
        // Reload all persons to get the updated list
        await loadAllPersons();
        return true;
      }
      return false;
    } catch (e) {
      _setError('Failed to add person: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Find a person by ID
  Future<Person?> findPersonById(int id) async {
    _setLoading(true);
    _clearError();

    try {
      final person = await _databaseService.getPersonById(id);
      return person;
    } catch (e) {
      _setError('Failed to find person: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Update an existing person
  Future<bool> updatePerson(Person person) async {
    _setLoading(true);
    _clearError();

    try {
      final rowsAffected = await _databaseService.updatePerson(person);
      
      if (rowsAffected > 0) {
        // Reload all persons to get the updated list
        await loadAllPersons();
        return true;
      }
      return false;
    } catch (e) {
      _setError('Failed to update person: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a person by ID
  Future<bool> deletePerson(int id) async {
    _setLoading(true);
    _clearError();

    try {
      final rowsDeleted = await _databaseService.deletePerson(id);
      
      if (rowsDeleted > 0) {
        // Reload all persons to get the updated list
        await loadAllPersons();
        return true;
      }
      return false;
    } catch (e) {
      _setError('Failed to delete person: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete all persons from the database
  Future<bool> deleteAllPersons() async {
    _setLoading(true);
    _clearError();

    try {
      final rowsDeleted = await _databaseService.deleteAllPersons();
      
      if (rowsDeleted >= 0) {
        // Clear the local list
        _persons = [];
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError('Failed to delete all persons: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get the count of persons in the database
  Future<int> getCount() async {
    try {
      return await _databaseService.getPersonCount();
    } catch (e) {
      _setError('Failed to get person count: $e');
      return 0;
    }
  }

  // Private helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    debugPrint(_errorMessage);
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
