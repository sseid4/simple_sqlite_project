# Clean Architecture Flow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                      PRESENTATION LAYER                          │
│                        (main.dart)                               │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  UI Widgets (Buttons, Forms, Lists, Dialogs)             │  │
│  │  - Add Person Form                                        │  │
│  │  - Search by ID                                           │  │
│  │  - Delete All Button                                      │  │
│  │  - Person List Display                                    │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────┬────────────────────────────────────────┘
                         │ Consumer<PersonProvider>
                         │ (State Management)
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                   STATE MANAGEMENT LAYER                         │
│                  (providers/person_provider.dart)                │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  PersonProvider extends ChangeNotifier                   │  │
│  │  - addPerson(name, age)                                   │  │
│  │  - findPersonById(id) ← NEW!                             │  │
│  │  - deleteAllPersons() ← NEW!                             │  │
│  │  - loadAllPersons()                                       │  │
│  │  - updatePerson(person)                                   │  │
│  │  - deletePerson(id)                                       │  │
│  │                                                            │  │
│  │  State: _persons, _isLoading, _errorMessage              │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────┬────────────────────────────────────────┘
                         │ Uses DatabaseService
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                      SERVICE LAYER                               │
│                (services/database_service.dart)                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  DatabaseService                                          │  │
│  │  - insertPerson(Person)                                   │  │
│  │  - getPersonById(id) ← NEW!                              │  │
│  │  - deleteAllPersons() ← NEW!                             │  │
│  │  - getAllPersons()                                        │  │
│  │  - updatePerson(Person)                                   │  │
│  │  - deletePerson(id)                                       │  │
│  │                                                            │  │
│  │  Converts: Map ↔ Person Model                            │  │
│  │  Error Handling & Validation                              │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────┬────────────────────────────────────────┘
                         │ Uses DatabaseHelper
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                       DATA LAYER                                 │
│                   (database_helper.dart)                         │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  DatabaseHelper                                           │  │
│  │  - init()                                                 │  │
│  │  - insert(Map)                                            │  │
│  │  - queryById(id) ← NEW!                                  │  │
│  │  - deleteAll() ← NEW!                                    │  │
│  │  - queryAllRows()                                         │  │
│  │  - update(Map)                                            │  │
│  │  - delete(id)                                             │  │
│  │  - queryRowCount()                                        │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────┬────────────────────────────────────────┘
                         │ Direct SQLite Operations
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                      DATABASE                                    │
│                   (SQLite - sqflite)                             │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Table: my_table                                          │  │
│  │  ┌──────────┬──────────┬──────────┐                      │  │
│  │  │   _id    │   name   │   age    │                      │  │
│  │  ├──────────┼──────────┼──────────┤                      │  │
│  │  │    1     │  'Bob'   │    23    │                      │  │
│  │  │    2     │  'Mary'  │    32    │                      │  │
│  │  └──────────┴──────────┴──────────┘                      │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘

              ┌─────────────────────────────────┐
              │      MODEL LAYER (Shared)       │
              │   (models/person_model.dart)    │
              │  ┌───────────────────────────┐  │
              │  │  Person Class             │  │
              │  │  - id: int?               │  │
              │  │  - name: String           │  │
              │  │  - age: int               │  │
              │  │  - toMap()                │  │
              │  │  - fromMap()              │  │
              │  │  - copyWith()             │  │
              │  └───────────────────────────┘  │
              └─────────────────────────────────┘


DATA FLOW EXAMPLE - Search Person by ID:

1. User enters ID and clicks "Search" button
   ↓
2. UI calls: provider.findPersonById(id)
   ↓
3. PersonProvider calls: databaseService.getPersonById(id)
   ↓
4. DatabaseService calls: dbHelper.queryById(id)
   ↓
5. DatabaseHelper executes: SELECT * FROM my_table WHERE _id = ?
   ↓
6. Returns Map<String, dynamic>? from database
   ↓
7. DatabaseService converts: Map → Person model
   ↓
8. PersonProvider receives Person object
   ↓
9. UI displays person in dialog
   ↓
10. Success! Clean separation at every layer!


BENEFITS OF THIS ARCHITECTURE:

✅ Each layer has ONE responsibility
✅ Easy to test each layer independently
✅ UI doesn't know about database details
✅ Database changes don't affect UI
✅ Can swap state management (Provider → Bloc/Riverpod)
✅ Can swap database (SQLite → Hive/Firebase)
✅ Production-ready and maintainable
✅ Follows Flutter best practices
```
