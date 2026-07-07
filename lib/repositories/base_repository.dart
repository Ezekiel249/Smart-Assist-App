import '../models/user_profile.dart';
import '../models/activity_event.dart';
import '../models/automation.dart';
import '../models/message.dart';

abstract class UserRepository {
  Future<UserProfile?> getUserProfile(String id);
  Future<void> saveUserProfile(UserProfile profile);
}

abstract class ActivityRepository {
  Future<List<ActivityEvent>> getActivities();
  Future<void> addActivity(ActivityEvent event);
  Future<void> clearActivities();
}

abstract class AutomationRepository {
  Future<List<Automation>> getAutomations();
  Future<void> saveAutomation(Automation automation);
  Future<void> deleteAutomation(String id);
}

abstract class ChatRepository {
  Future<List<Message>> getMessages();
  Future<void> addMessage(Message message);
  Future<void> clearChat();
}
