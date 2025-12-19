import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../services/database_service.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  final _uuid = const Uuid();

  List<Task> get tasks => _tasks.where((task) => !task.completed).toList();
  List<Task> get completedTasks => _tasks.where((task) => task.completed).toList();

  TaskProvider() {
    loadTasks();
  }

  Future<void> loadTasks() async {
    _tasks = await DatabaseService.instance.readAllTasks();
    notifyListeners();
  }

  Future<void> addTask(String title) async {
    final task = Task(
      id: _uuid.v4(),
      title: title,
      completed: false,
      createdAt: DateTime.now(),
    );

    await DatabaseService.instance.createTask(task);
    _tasks.add(task);
    notifyListeners();
  }

  Future<void> toggleTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      final task = _tasks[index];
      final updatedTask = task.copyWith(completed: !task.completed);
      
      await DatabaseService.instance.updateTask(updatedTask);
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    await DatabaseService.instance.deleteTask(id);
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }
}