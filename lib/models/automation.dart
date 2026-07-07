class Automation {
  final String id;
  String name;
  String trigger;
  String action;
  bool enabled;
  final DateTime createdAt;
  DateTime? lastRunAt;
  int runCount;

  Automation({
    required this.id,
    required this.name,
    required this.trigger,
    required this.action,
    this.enabled = true,
    required this.createdAt,
    this.lastRunAt,
    this.runCount = 0,
  });

  factory Automation.fromJson(Map<String, dynamic> json) {
    return Automation(
      id: json['id'] as String,
      name: json['name'] as String,
      trigger: json['trigger'] as String,
      action: json['action'] as String,
      enabled: json['enabled'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastRunAt: json['lastRunAt'] != null ? DateTime.parse(json['lastRunAt'] as String) : null,
      runCount: json['runCount'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'trigger': trigger,
      'action': action,
      'enabled': enabled,
      'createdAt': createdAt.toIso8601String(),
      'lastRunAt': lastRunAt?.toIso8601String(),
      'runCount': runCount,
    };
  }
}

const List<String> automationTriggers = [
  'New email received',
  'Scheduled — daily 9 AM',
  'Scheduled — weekly Monday',
  'New calendar event',
  'New Slack message',
  'New GitHub issue',
  'New HubSpot contact',
  'Zapier webhook received',
  'Manual trigger',
];

const List<String> automationActions = [
  'Send email via Gmail',
  'Create calendar event',
  'Post to Slack',
  'Send SMS via Twilio',
  'Create Notion page',
  'Update Airtable record',
  'Create HubSpot contact',
  'Open GitHub issue',
  'Trigger Zapier webhook',
  'Generate AI summary',
  'Send WhatsApp message',
];