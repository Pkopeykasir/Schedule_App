import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
enum Priority {
  @HiveField(0)
  low,

  @HiveField(1)
  medium,

  @HiveField(2)
  high,
}

@HiveType(typeId: 1)
class Task {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  DateTime dateTime;

  @HiveField(3)
  Priority priority;

  @HiveField(4)
  String? description;

  @HiveField(5)
  bool isDone;

  @HiveField(6)
  bool isRepeating;

  Task({
    required this.id,
    required this.title,
    required this.dateTime,
    this.priority = Priority.medium,
    this.description,
    this.isDone = false,
    this.isRepeating = false,
  });
}