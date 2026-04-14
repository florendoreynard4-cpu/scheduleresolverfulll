import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../models/schedule_analysis.dart';
import '../services/ai_schedule_services.dart';

class ScheduleProvider with ChangeNotifier {
  final AIScheduleService _aiService = AIScheduleService();

  List<TaskModel> _tasks = [];
  ScheduleAnalysis? _currentAnalysis;
  bool _isLoading = false;
  String? _errorMessage;

  List<TaskModel> get tasks => _tasks;
  ScheduleAnalysis? get currentAnalysis => _currentAnalysis;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void addTask(TaskModel task) {
    _tasks.add(task);
    notifyListeners();
  }

  void updateTask(TaskModel updatedTask) {
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((task) => task.id == taskId);
    notifyListeners();
  }

  Future<void> analyzeSchedule() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentAnalysis = await _aiService.analyzeSchedule(_tasks);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void completeTask(String taskId) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(isCompleted: true);
      notifyListeners();
    }
  }

  List<TaskModel> getTasksByDate(DateTime date) {
    return _tasks.where((task) {
      return task.scheduledTime.year == date.year &&
          task.scheduledTime.month == date.month &&
          task.scheduledTime.day == date.day;
    }).toList();
  }

  List<TaskModel> get highPriorityTasks {
    return _tasks
        .where((task) => task.priority == 'high' && !task.isCompleted)
        .toList();
  }

  List<TaskModel> get todayTasks {
    final now = DateTime.now();
    return getTasksByDate(now);
  }
}