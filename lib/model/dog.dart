class Dog {
  final int? id;
  final String name;
  final int age;

  Dog({this.id, required this.name, required this.age});

  Map<String, Object?> toMap() {
    return {'id': id, 'name': name, 'age': age};
  }

  factory Dog.fromMap(Map<String, Object?> map) {
    return Dog(
      id: map['id'] as int?,
      name: map['name'] as String,
      age: map['age'] as int,
    );
  }
}
