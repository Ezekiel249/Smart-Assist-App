import 'package:flutter/foundation.dart';

class IntegrationStore extends ChangeNotifier {
  // Map<integrationId, Map<fieldKey, value>>
  final Map<String, Map<String, String>> _connected = {};

  bool isConnected(String id) => _connected.containsKey(id);

  Map<String, String>? getCredentials(String id) => _connected[id];

  List<String> get connectedIds => _connected.keys.toList();

  void connect(String id, Map<String, String> credentials) {
    _connected[id] = Map.from(credentials);
    notifyListeners();
  }

  void disconnect(String id) {
    _connected.remove(id);
    notifyListeners();
  }
}