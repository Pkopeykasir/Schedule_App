import 'package:flutter/material.dart';
import '../models/task.dart';
import 'task_edit_screen.dart';
import '../services/storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final storage = StorageService();

  List<Task> get todayTasks {
    final now = DateTime.now();
    return storage.getTasksByDate(now);
  }

  void toggleTask(Task task) {
    setState(() {
      task.isDone = !task.isDone;
      storage.updateTask(task);
    });
  }

  void refresh() {
    setState(() {});
  }


  @override
  Widget build(BuildContext context) {
    final tasks = todayTasks;
    final completed = tasks.where((t) => t.isDone).length;

    return Scaffold(
      appBar: AppBar(title: Text("Мой день")),
      body: Column(
        children: [
          // Статистика
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Text("Задач сегодня: ${todayTasks.length}"),
                Text("Выполнено: $completed"),
              ],
            ),
          ),

          // Список задач
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];

                return ListTile(
                  title: Text(task.title),
                  subtitle: Text(task.dateTime.toString()),
                  
                  leading: Checkbox(
                    value: task.isDone,
                    onChanged: (_) => toggleTask(task),
                  ),

                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TaskEditScreen(task: task),
                      ),
                    );

                    if (result != null) {
                      if (result is Task) {
                        // Редактирование
                        storage.updateTask(result);
                      } else if (result is Map && result["action"] == "delete") {
                        // Удаление
                        storage.deleteTask(result["taskId"]);
                      }

                      refresh();
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),

      // Кнопка добавления задачи
  floatingActionButton: FloatingActionButton(
    onPressed: () async {
      final newTask = await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TaskEditScreen()),
      );

      if (newTask != null) {
        storage.addTask(newTask);
        refresh();
      }
    },
  child: Icon(Icons.add),
  ),
    );
  }
}
