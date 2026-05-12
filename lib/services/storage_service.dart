import 'package:hive/hive.dart';
import '../models/task.dart';

class StorageService {
  final Box<Task> box = Hive.box<Task>('tasks');

  bool isSameDate(DateTime a, DateTime b) { // Сравнение дат для фильтрации задач
    return a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;
  }

  List<Task> getTasks() { // Получение списка задач
    final tasks = box.values.toList();

    tasks.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    
    return tasks;
  }

  List<Task> getTasksByDate(DateTime date) { // Получение списка задач по запрошенной дате
    final tasks = box.values.where((task) {
      return !task.isDone &&
        isSameDate(task.dateTime, date);
    }).toList();

    tasks.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    return tasks;
  }

  List<Task> getCompletedTasks() { // Полчение списка завершённых задач
    final tasks = box.values.where((task) => task.isDone).toList();
    
    tasks.sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return tasks;
  }

  void addTask(Task task) { // Добавление задачи
    box.put(task.id, task);
  }

  void updateTask(Task task) { // Изменение задачи
    box.put(task.id, task);
  }

  void deleteTask(String id) { // Удаление задачи
    box.delete(id);
  }
}