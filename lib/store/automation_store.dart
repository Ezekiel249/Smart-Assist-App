import 'package:flutter/foundation.dart';
import '../models/automation.dart';
import '../repositories/base_repository.dart';

class AutomationStore extends ChangeNotifier {
  final AutomationRepository _repository;
  List<Automation> _automations = [];
  bool _isLoading = false;

  AutomationStore(this._repository) {
    loadAutomations();
  }

  List<Automation> get automations => _automations;
  bool get isLoading => _isLoading;

  Future<void> loadAutomations() async {
    _isLoading = true;
    notifyListeners();

    _automations = await _repository.getAutomations();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleEnabled(String id) async {
    final index = _automations.indexWhere((a) => a.id == id);
    if (index >= 0) {
      _automations[index].enabled = !_automations[index].enabled;
      await _repository.saveAutomation(_automations[index]);
      notifyListeners();
    }
  }

  Future<void> updateAutomation(String id, {String? name, String? trigger, String? action}) async {
    final index = _automations.indexWhere((a) => a.id == id);
    if (index >= 0) {
      if (name != null) _automations[index].name = name;
      if (trigger != null) _automations[index].trigger = trigger;
      if (action != null) _automations[index].action = action;
      await _repository.saveAutomation(_automations[index]);
      notifyListeners();
    }
  }

  Future<void> addAutomation(Automation automation) async {
    await _repository.saveAutomation(automation);
    await loadAutomations();
  }

  Future<void> deleteAutomation(String id) async {
    await _repository.deleteAutomation(id);
    await loadAutomations();
  }
}