import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../widgets/task_tile.dart';
import '../widgets/empty_state.dart';

class CompletedScreen extends StatefulWidget {
  const CompletedScreen({super.key});

  @override
  State<CompletedScreen> createState() => _CompletedScreenState();
}

class _CompletedScreenState extends State<CompletedScreen> {
  final storage = StorageService();

  void restoreTask(Task task) {
    setState(() {
      task.isDone = false;
      storage.updateTask(task);
    });
  }

  void deleteTask(Task task) {
    setState(() {
      storage.deleteTask(task.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = storage.getCompletedTasks();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Завершённые"),
      ),

      body: tasks.isEmpty
          ? const EmptyState(
              text: "Архив пуст",
              icon: Icons.archive_outlined,
            )
          : ListView.builder( // Создание списка завершённых задач
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];

                return Dismissible(
                  key: Key(task.id),

                  direction: DismissDirection.endToStart,

                  onDismissed: (_) { // Удаляет задачу при свайпе справа налево
                    deleteTask(task);
                  },

                  background: Container( // Фон при свайпе
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                    ),
                  ),

                  child: TaskTile(
                    task: task,

                    onToggle: () {
                      restoreTask(task);
                    },

                    onTap: () {},
                  )
                );
              },
            ),
    );
  }
}