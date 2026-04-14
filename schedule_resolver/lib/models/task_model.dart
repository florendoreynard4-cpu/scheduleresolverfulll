class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime scheduledTime;
  final int durationMinutes;
  final String priority;
  final bool isCompleted;
  final String? category;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledTime,
    required this.durationMinutes,
    this.priority = 'medium',
    this.isCompleted = false,
    this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'scheduledTime': scheduledTime.toIso8601String(),
      'durationMinutes': durationMinutes,
      'priority': priority,
      'isCompleted': isCompleted,
      'category': category,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      scheduledTime: DateTime.parse(json['scheduledTime']),
      durationMinutes: json['durationMinutes'],
      priority: json['priority'] ?? 'medium',
      isCompleted: json['isCompleted'] ?? false,
      category: json['category'],
    );
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? scheduledTime,
    int? durationMinutes,
    String? priority,
    bool? isCompleted,
    String? category,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
    );
  }
}