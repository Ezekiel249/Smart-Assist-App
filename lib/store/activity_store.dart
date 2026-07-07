import 'package:flutter/material.dart';
import '../models/activity_event.dart';
import '../repositories/base_repository.dart';

class ActivityStore extends ChangeNotifier {
  final ActivityRepository _repository;
  List<ActivityEvent> _activities = [];
  bool _isLoading = false;

  ActivityStore(this._repository) {
    loadActivities();
  }

  List<ActivityEvent> get activities => _activities;
  bool get isLoading => _isLoading;

  List<ActivityEvent> byCategory(ActivityCategory? category) {
    if (category == null) return _activities;
    return _activities.where((a) => a.category == category).toList();
  }

  Future<void> loadActivities() async {
    _isLoading = true;
    notifyListeners();

    _activities = await _repository.getActivities();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addActivity(ActivityEvent event) async {
    await _repository.addActivity(event);
    await loadActivities();
  }

  Future<void> log({
    required String title,
    required String description,
    required ActivityCategory category,
    required IconData icon,
    required Color color,
  }) async {
    final event = ActivityEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      category: category,
      icon: icon,
      color: color,
      timestamp: DateTime.now(),
    );
    await addActivity(event);
  }

  Future<void> clear() async {
    await _repository.clearActivities();
    _activities = [];
    notifyListeners();
  }
}