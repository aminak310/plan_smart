class TaskModel {
  final String id;
  final String title;
  final String description;
  final String priority;
  final DateTime dueDate;
  final bool isCompleted;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    required this.isCompleted,
  });

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      priority: map['priority'],
      dueDate: DateTime.parse(map['due_date']),
      isCompleted: map['is_completed'],
    );
  }
}