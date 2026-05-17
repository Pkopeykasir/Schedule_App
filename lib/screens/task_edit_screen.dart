import 'package:flutter/material.dart';
import '../models/task.dart';
import 'package:uuid/uuid.dart';
import '../utils/date_formatter.dart';
import '../services/notification_service.dart';
import '../services/settings_service.dart';

class TaskEditScreen extends StatefulWidget {
  final Task? task;
  final DateTime? selectedDate;

  const TaskEditScreen({
    super.key, 
    this.task,
    this.selectedDate
  });

  @override
  _TaskEditScreenState createState() => _TaskEditScreenState();
}

class _TaskEditScreenState extends State<TaskEditScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime? selectedDateTime;
  Priority selectedPriority = Priority.medium;
  bool isRepeating = false;

  String getPriorityName(Priority priority) {
    switch (priority) {
      case Priority.low:
        return 'Низкий';

      case Priority.medium:
        return 'Средний';

      case Priority.high:
        return 'Высокий';
    }
  }

  Color getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.low:
        return Colors.green;

      case Priority.medium:
        return Colors.orange;

      case Priority.high:
        return Colors.red;
    }
  }

  void pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDateTime ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: selectedDateTime != null
        ? TimeOfDay.fromDateTime(selectedDateTime!)
        : TimeOfDay.now(),
    );

    if (time == null) return;

    setState(() {
      selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  @override
  void initState() {
    super.initState();

    if (widget.task != null) {
      final task = widget.task!;

      _titleController.text = task.title;
      _descriptionController.text = task.description ?? "";
      selectedDateTime = task.dateTime;
      selectedPriority = task.priority;
      isRepeating = task.isRepeating;
    } else { // Условие если создание новой задачи из календаря
    selectedDateTime = widget.selectedDate ?? DateTime.now();
    }
  }

  Future<void> saveTask() async {
    if (_titleController.text.trim().isEmpty || selectedDateTime == null) {
      return;
    }

    final task = Task(
      id: widget.task?.id ?? Uuid().v4(), // Сохранение id при редактировании
      title: _titleController.text.trim(),
      dateTime: selectedDateTime!,
      priority: selectedPriority,
      description: _descriptionController.text.trim(),
      isRepeating: isRepeating,
      isDone: widget.task?.isDone ?? false,
    );

    final notificationsEnabled =
      await SettingsService.notificationsEnabled();

    if (notificationsEnabled && task.dateTime.isAfter(DateTime.now())) {
      await NotificationService.instance.scheduleNotification(
        id: task.hashCode,
        title: 'Напоминание',
        body: task.title,
        scheduledDate: task.dateTime,
      );
    }

    Navigator.pop(context, task);
  }

  String formatDateTime() {
    if (selectedDateTime == null) {
      return "Выбрать дату и время";
    }
    return DateFormatter.formatDateTime(
      selectedDateTime!,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? "Новая задача" : "Редактирование"),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            // Название
            TextField(
              autofocus: true,
              controller: _titleController,
              decoration: InputDecoration(
                labelText: "Название задачи",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // Дата и время
            OutlinedButton.icon(
              onPressed: pickDateTime,
              icon: const Icon(Icons.calendar_month),
              label: Text(formatDateTime()),
            ),

            const SizedBox(height: 16),

            // Выбор приоритета
            DropdownButtonFormField<Priority>(
              initialValue: selectedPriority,
              decoration: InputDecoration(
                labelText: "Приоритет",
                border: OutlineInputBorder(),
              ),
              items: Priority.values.map((priority) {
                return DropdownMenuItem(
                  value: priority,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 6,
                        backgroundColor: getPriorityColor(priority),
                      ),

                      const SizedBox(width: 10),

                      Text(getPriorityName(priority)),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedPriority = value!;
                });
              },
            ),

            const SizedBox(height: 16),

            // Описание
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Описание (опционально)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // Повторение задачи
            SwitchListTile(
              title: Text("Повторять задачу"),
              value: isRepeating,
              onChanged: (value) {
                setState(() {
                  isRepeating = value;
                });
              },
            ),

            const SizedBox(height: 24),

            // Кнопка сохранения
            ElevatedButton(
              onPressed: saveTask,
              child: Text("Сохранить"),
            ),
            
            // Кнопка удаления
            if (widget.task != null)
              TextButton(
                onPressed: () {
                  Navigator.pop(context, {
                    "action": "delete",
                    "taskId": widget.task!.id,
                  });
                },
                child: Text(
                  "Удалить",
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }
}