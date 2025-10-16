// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:simple_sqlite_project/database_helper.dart';
import 'package:simple_sqlite_project/services/database_service.dart';

import 'package:simple_sqlite_project/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    // Create a mock database service for testing
    final dbHelper = DatabaseHelper();
    final databaseService = DatabaseService(dbHelper);
    
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(databaseService: databaseService));

    // Verify that the app title is displayed
    expect(find.text('SQLite - Clean Architecture'), findsOneWidget);
    
    // Verify that the main UI elements are present
    expect(find.text('Add New Person'), findsOneWidget);
    expect(find.text('Search Person by ID'), findsOneWidget);
    expect(find.text('Actions'), findsOneWidget);
  });
}
