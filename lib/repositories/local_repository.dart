import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../models/activity_event.dart';
import '../models/automation.dart';
import '../models/message.dart';
import '../services/storage_service.dart';
import 'base_repository.dart';

class LocalUserRepository implements UserRepository {
  final String userId;
  late final String _key;

  LocalUserRepository(this.userId) {
    _key = '${userId}_user_profile';
  }

  @override
  Future<UserProfile?> getUserProfile(String id) async {
    final json = StorageService.getJson(_key);
    if (json != null) {
      return UserProfile.fromJson(json);
    }
    // Return specific profile for our mock users
    switch (userId) {
      case '1':
        return UserProfile(
          id: '1',
          name: 'Alice Admin',
          email: 'admin@example.com',
          bio: 'System administrator managing all workflows.',
          role: 'Administrator',
        );
      case '2':
        return UserProfile(
          id: '2',
          name: 'Bob User',
          email: 'user@example.com',
          bio: 'Building smarter workflows with SmartAssist.',
          role: 'Product Manager',
        );
      case '3':
        return UserProfile(
          id: '3',
          name: 'Charlie Guest',
          email: 'guest@example.com',
          bio: 'Exploring what SmartAssist has to offer.',
          role: 'Guest',
        );
      default:
        return UserProfile(
          id: userId,
          name: 'Unknown User',
          email: 'unknown@example.com',
          bio: '',
          role: 'User',
        );
    }
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    await StorageService.setJson(_key, profile.toJson());
  }
}

class LocalActivityRepository implements ActivityRepository {
  final String userId;
  late final String _key;

  LocalActivityRepository(this.userId) {
    _key = '${userId}_activity_events';
  }

  @override
  Future<List<ActivityEvent>> getActivities() async {
    final list = StorageService.getJsonList(_key);
    if (list != null) {
      return list.map((e) => ActivityEvent.fromJson(e)).toList();
    }
    return _getInitialActivities();
  }

  @override
  Future<void> addActivity(ActivityEvent event) async {
    final activities = await getActivities();
    activities.insert(0, event);
    await StorageService.setJsonList(_key, activities.map((e) => e.toJson()).toList());
  }

  @override
  Future<void> clearActivities() async {
    await StorageService.remove(_key);
  }

  List<ActivityEvent> _getInitialActivities() {
    return [
      ActivityEvent(
        id: '1',
        title: 'Automation Triggered',
        description: 'Monthly Report Generator executed successfully.',
        category: ActivityCategory.automation,
        icon: Icons.auto_awesome_rounded,
        color: const Color(0xFF8B5CF6),
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      ActivityEvent(
        id: '2',
        title: 'New Integration',
        description: 'Successfully connected to HubSpot CRM.',
        category: ActivityCategory.integration,
        icon: Icons.hub_rounded,
        color: const Color(0xFF10B981),
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      ActivityEvent(
        id: '3',
        title: 'Smart Search',
        description: 'Found 12 relevant documents for "Q3 Strategy".',
        category: ActivityCategory.chat,
        icon: Icons.search_rounded,
        color: const Color(0xFF2563EB),
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      ),
    ];
  }
}

class LocalAutomationRepository implements AutomationRepository {
  final String userId;
  late final String _key;

  LocalAutomationRepository(this.userId) {
    _key = '${userId}_automations';
  }

  @override
  Future<List<Automation>> getAutomations() async {
    final list = StorageService.getJsonList(_key);
    if (list != null) {
      return list.map((e) => Automation.fromJson(e)).toList();
    }
    return _getInitialAutomations();
  }

  @override
  Future<void> saveAutomation(Automation automation) async {
    final automations = await getAutomations();
    final index = automations.indexWhere((e) => e.id == automation.id);
    if (index >= 0) {
      automations[index] = automation;
    } else {
      automations.add(automation);
    }
    await StorageService.setJsonList(_key, automations.map((e) => e.toJson()).toList());
  }

  @override
  Future<void> deleteAutomation(String id) async {
    final automations = await getAutomations();
    automations.removeWhere((e) => e.id == id);
    await StorageService.setJsonList(_key, automations.map((e) => e.toJson()).toList());
  }

  List<Automation> _getInitialAutomations() {
    return [
      Automation(
        id: '1',
        name: 'Report Generator',
        trigger: 'Scheduled — daily 9 AM',
        action: 'Send email via Gmail',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        runCount: 28,
        lastRunAt: DateTime.now().subtract(const Duration(hours: 4)),
      ),
      Automation(
        id: '2',
        name: 'Slack Notifier',
        trigger: 'New GitHub issue',
        action: 'Post to Slack',
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        runCount: 142,
        lastRunAt: DateTime.now().subtract(const Duration(minutes: 12)),
      ),
    ];
  }
}

class LocalChatRepository implements ChatRepository {
  final String userId;
  late final String _key;

  LocalChatRepository(this.userId) {
    _key = '${userId}_chat_messages';
  }

  @override
  Future<List<Message>> getMessages() async {
    final list = StorageService.getJsonList(_key);
    if (list != null) {
      return list.map((e) => Message.fromJson(e)).toList();
    }
    return [
      Message(
        id: '1',
        text: 'Hello! I am your AI assistant. How can I help you today?',
        isUser: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
    ];
  }

  @override
  Future<void> addMessage(Message message) async {
    final messages = await getMessages();
    messages.add(message);
    await StorageService.setJsonList(_key, messages.map((e) => e.toJson()).toList());
  }

  @override
  Future<void> clearChat() async {
    await StorageService.remove(_key);
  }
}
