import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import 'task_edit_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final storage = StorageService();

  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();

  List<Task> getTasksForDay(DateTime day) {
    return storage.getTasksByDate(day);
  }

  void refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dayTasks = storage.getTasksByDate(selectedDay);

    return Scaffold(
      appBar: AppBar(title: const Text("Календарь")),

      body: Column(
        children: [
          // Календарь
          TableCalendar(
            firstDay: DateTime.utc(2020),
            lastDay: DateTime.utc(2030),
            focusedDay: focusedDay,

            selectedDayPredicate: (day) =>
                isSameDay(selectedDay, day),

            onDaySelected: (selected, focused) {
              setState(() {
                selectedDay = selected;
                focusedDay = focused;
              });
            },

            eventLoader: (day) {
              return storage.getTasksByDate(day);
            },
          ),

          const SizedBox(height: 8),

          // Список задач
          Expanded(
            child: dayTasks.isEmpty
                ? const Center(
                    child: Text("Нет задач на этот день"),
                  )
                : ListView.builder(
                    itemCount: dayTasks.length,
                    itemBuilder: (context, index) {
                      final task = dayTasks[index];

                      return ListTile(
                        title: Text(task.title),
                        subtitle: Text(task.dateTime.toString()),

                        leading: Checkbox(
                          value: task.isDone,
                          onChanged: (_) {
                            setState(() {
                              task.isDone = !task.isDone;
                              storage.updateTask(task);
                            });
                          },
                        ),

                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TaskEditScreen(task: task),
                            ),
                          );

                          if (result != null) {
                            if (result is Task) {
                              storage.updateTask(result);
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

      // Добавление задачи
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newTask = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaskEditScreen(
                selectedDate: selectedDay,
              ),
            ),
          );

          if (newTask != null) {
            storage.addTask(newTask);
            refresh();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}