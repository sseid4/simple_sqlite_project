import '../database_helper.dart';
import '../models/person_model.dart';

/// Service layer that handles all database operations
/// This separates business logic from the database implementation
class DatabaseService {
  final DatabaseHelper _dbHelper;

  DatabaseService(this._dbHelper);

  /// Initialize the database
  Future<void> initialize() async {
    await _dbHelper.init();
  }

  /// Insert a new person into the database
  Future<int> insertPerson(Person person) async {
    try {
      final id = await _dbHelper.insert(person.toMap());
      return id;
    } catch (e) {
      throw Exception('Failed to insert person: $e');
    }
  }

  /// Get all persons from the database
  Future<List<Person>> getAllPersons() async {
    try {
      final rows = await _dbHelper.queryAllRows();
      return rows.map((row) => Person.fromMap(row)).toList();
    } catch (e) {
      throw Exception('Failed to fetch persons: $e');
    }
  }

  /// Get a specific person by ID
  Future<Person?> getPersonById(int id) async {
    try {
      final row = await _dbHelper.queryById(id);
      if (row != null) {
        return Person.fromMap(row);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch person by ID: $e');
    }
  }

  /// Update an existing person
  Future<int> updatePerson(Person person) async {
    try {
      if (person.id == null) {
        throw Exception('Person ID cannot be null for update operation');
      }
      final rowsAffected = await _dbHelper.update(person.toMap());
      return rowsAffected;
    } catch (e) {
      throw Exception('Failed to update person: $e');
    }
  }

  /// Delete a person by ID
  Future<int> deletePerson(int id) async {
    try {
      final rowsDeleted = await _dbHelper.delete(id);
      return rowsDeleted;
    } catch (e) {
      throw Exception('Failed to delete person: $e');
    }
  }

  /// Delete all persons from the database
  Future<int> deleteAllPersons() async {
    try {
      final rowsDeleted = await _dbHelper.deleteAll();
      return rowsDeleted;
    } catch (e) {
      throw Exception('Failed to delete all persons: $e');
    }
  }

  /// Get the total count of persons in the database
  Future<int> getPersonCount() async {
    try {
      return await _dbHelper.queryRowCount();
    } catch (e) {
      throw Exception('Failed to get person count: $e');
    }
  }
}
