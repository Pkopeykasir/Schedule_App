import 'package:hive/hive.dart';
import '../models/task.dart';

class StorageService {
  final Box<Task> box = Hive.box<Task>('tasks');

  List<Task> getTasks() {
    final tasks = box.values.toList();

    tasks.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    
    return tasks;
  }

  void addTask(Task task) {
    box.put(task.id, task);
  }

  void deleteTask(String id) {
    box.delete(id);
  }

  void updateTask(Task task) {
    box.put(task.id, task);
  }

  List<Task> getTasksByDate(DateTime date) {
    return box.values.where((task) {
      return task.dateTime.year == date.year &&
          task.dateTime.month == date.month &&
          task.dateTime.day == date.day;
    }).toList();
  }
}