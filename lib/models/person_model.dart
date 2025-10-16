class Person {
  final int? id;
  final String name;
  final int age;

  Person({
    this.id,
    required this.name,
    required this.age,
  });

  // Convert a Person object into a Map object
  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'name': name,
      'age': age,
    };
  }

  // Convert a Map object into a Person object
  factory Person.fromMap(Map<String, dynamic> map) {
    return Person(
      id: map['_id'] as int?,
      name: map['name'] as String,
      age: map['age'] as int,
    );
  }

  // Create a copy of the Person with some modified fields
  Person copyWith({
    int? id,
    String? name,
    int? age,
  }) {
    return Person(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
    );
  }

  @override
  String toString() {
    return 'Person{id: $id, name: $name, age: $age}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Person &&
        other.id == id &&
        other.name == name &&
        other.age == age;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ age.hashCode;
}
