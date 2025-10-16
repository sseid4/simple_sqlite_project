# SQLite Project - Clean Architecture Implementation

## Overview
This Flutter application demonstrates proper separation of concerns with a clean architecture pattern for SQLite database operations.

## Architecture Layers

### 1. **Data Layer** (`database_helper.dart`)
- Low-level database operations
- Direct interaction with SQLite
- CRUD operations on raw data

### 2. **Service Layer** (`services/database_service.dart`)
- Business logic for database operations
- Converts between database maps and model objects
- Error handling and validation
- **Separation of concerns**: Database operations are isolated from UI

### 3. **Model Layer** (`models/person_model.dart`)
- Data models representing database entities
- Type-safe data structures
- Conversion methods (toMap, fromMap)
- Immutability with copyWith method

### 4. **State Management Layer** (`providers/person_provider.dart`)
- Handles UI state and events
- Manages loading states and errors
- Uses Provider pattern (ChangeNotifier)
- **Separation from UI**: Business logic separate from widgets

### 5. **Presentation Layer** (`main.dart`)
- UI components
- User interactions
- Displays data from state management layer
- **No direct database access**

## New Features (Part 2)

### Query by ID
```dart
// In DatabaseHelper
Future<Map<String, dynamic>?> queryById(int id)

// In DatabaseService
Future<Person?> getPersonById(int id)

// In PersonProvider
Future<Person?> findPersonById(int id)
```

### Delete All Records
```dart
// In DatabaseHelper
Future<int> deleteAll()

// In DatabaseService
Future<int> deleteAllPersons()

// In PersonProvider
Future<bool> deleteAllPersons()
```

## How to Use

### Search for a Person by ID
1. Enter the person's ID in the "Search Person by ID" field
2. Click the "Search" button
3. A dialog will display the person's information if found

### Delete All Records
1. Click the "Delete All Persons" button
2. Confirm the deletion in the dialog
3. All records will be removed from the database

### Add a Person
1. Enter name and age in the form
2. Click "Insert Person"
3. The person will be added and the list will refresh

### Other Operations
- **Query All**: Refresh the list of all persons
- **Update**: Updates person with ID 1 (if exists)
- **Delete Last**: Removes the last person in the list
- **Delete Individual**: Click the delete icon on any person in the list

## Benefits of Clean Architecture

1. **Separation of Concerns**: Each layer has a single responsibility
2. **Testability**: Easy to unit test each layer independently
3. **Maintainability**: Changes in one layer don't affect others
4. **Scalability**: Easy to add new features
5. **Readability**: Clear structure and organization
6. **Reusability**: Service layer can be used by multiple UI components

## Project Structure
```
lib/
├── main.dart                          # UI Layer
├── database_helper.dart               # Data Layer
├── models/
│   └── person_model.dart             # Data Models
├── services/
│   └── database_service.dart         # Business Logic
└── providers/
    └── person_provider.dart          # State Management
```

## Dependencies
- `sqflite`: SQLite database
- `path_provider`: File system paths
- `path`: Path manipulation
- `provider`: State management

## Running the App
```bash
flutter pub get
flutter run
```

## Testing
The clean architecture makes it easy to test each layer:
- **Unit Tests**: Test models, services, and providers
- **Widget Tests**: Test UI components
- **Integration Tests**: Test complete user flows
