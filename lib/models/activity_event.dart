import 'package:flutter/material.dart';

enum ActivityCategory { chat, automation, integration, system }

class ActivityEvent {
  final String id;
  final String title;
  final String description;
  final ActivityCategory category;
  final IconData icon;
  final Color color;
  final DateTime timestamp;

  ActivityEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    required this.color,
    required this.timestamp,
  });

  factory ActivityEvent.fromJson(Map<String, dynamic> json) {
    return ActivityEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: ActivityCategory.values.firstWhere(
        (e) => e.toString() == json['category'],
        orElse: () => ActivityCategory.system,
      ),
      icon: IconData(json['icon_code'] as int, fontFamily: 'MaterialIcons'),
      color: Color(json['color_value'] as int),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.toString(),
      'icon_code': icon.codePoint,
      'color_value': color.toARGB32(),
      'timestamp': timestamp.toIso8601String(),
    };
  }
}