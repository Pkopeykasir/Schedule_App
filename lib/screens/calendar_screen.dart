import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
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

  String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  String formatDate(DateTime dateTime) {
    return DateFormat('d MMMM yyyy', 'ru_RU').format(dateTime);
  }

  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();
  CalendarFormat calendarFormat = CalendarFormat.month;

  List<Task> getTasksForDay(DateTime day) {
    return storage.getTasksByDate(day);
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDay,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        selectedDay = picked;
        focusedDay = picked;
      });
    }
  }

  void refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dayTasks = storage.getTasksByDate(selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: pickDate, // Выбор даты при нажатии по строке
          borderRadius: BorderRadius.circular(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                DateFormat('d MMMM yyyy','ru_RU',).format(selectedDay),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () { // Возвращение к сегодняшней дате при нажатии на иконку
              setState(() {
                selectedDay = DateTime.now();
                focusedDay = DateTime.now();
              });
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // Календарь
          TableCalendar(
            locale: 'ru_RU',
            firstDay: DateTime.utc(2020),
            lastDay: DateTime.utc(2030),
            focusedDay: focusedDay,

            calendarFormat: calendarFormat,

            onFormatChanged: (format) {
              setState(() {
                calendarFormat = format;
              });
            },

            availableCalendarFormats: const {
              CalendarFormat.month: 'Месяц',
              CalendarFormat.twoWeeks: '2 недели',
              CalendarFormat.week: 'Неделя',
            },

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

                        onTap: () async { // Редактирование задачи по нажатию 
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