class Habit {
  String? id;
  String name;
  String description;
  DateTime startDate;
  bool isCompleted;

  Habit({
    this.id ,
    required this.name,
    required this.description,
    required this.startDate,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory Habit.fromMap(String id, Map<String, dynamic> map) {
    return Habit(
      id: id,
      name: map['name'],
      description: map['description'],
      startDate: DateTime.parse(map['startDate']),
      isCompleted: map['isCompleted'],
    );
  }
}
