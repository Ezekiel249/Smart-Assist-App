import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../repositories/base_repository.dart';

class ChatStore extends ChangeNotifier {
  final ChatRepository _repository;
  List<Message> _messages = [];
  bool _isLoading = false;
  String _inputValue = '';
  bool _isTyping = false;

  ChatStore(this._repository) {
    loadMessages();
  }

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  String get inputValue => _inputValue;
  bool get isTyping => _isTyping;

  void setInputValue(String value) {
    _inputValue = value;
    notifyListeners();
  }

  Future<void> loadMessages() async {
    _isLoading = true;
    notifyListeners();

    _messages = await _repository.getMessages();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    final userMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    await _repository.addMessage(userMessage);
    await loadMessages();

    // Simulate AI response
    _inputValue = '';
    _isTyping = true;
    notifyListeners();

    Future.delayed(const Duration(seconds: 1), () async {
      final aiMessage = Message(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        text: 'I received your message: "$text". How can I assist further?',
        isUser: false,
        timestamp: DateTime.now(),
      );
      await _repository.addMessage(aiMessage);
      _isTyping = false;
      await loadMessages();
    });
  }

  Future<void> clearChat() async {
    await _repository.clearChat();
    _messages = [];
    notifyListeners();
  }
}