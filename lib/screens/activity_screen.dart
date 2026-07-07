import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../store/activity_store.dart';
import '../models/activity_event.dart';
import '../components/screen_header.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  ActivityCategory? _filter;

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'yesterday';
    return '${diff.inDays}d ago';
  }

  String _dateLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    if (date == today) return 'Today';
    if (date == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ActivityStore>(
      builder: (context, store, _) {
        final events = store.byCategory(_filter);

        // Group by date label
        final grouped = <String, List<ActivityEvent>>{};
        for (final e in events) {
          final label = _dateLabel(e.timestamp);
          grouped.putIfAbsent(label, () => []).add(e);
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          body: Column(
            children: [
              ScreenHeader(
                title: 'Activity',
                subtitle: '${events.length} event${events.length != 1 ? "s" : ""}',
              ),

              // Filter row
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                margin: const EdgeInsets.only(right: 8, bottom: 5, top: 3),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(label: 'All', active: _filter == null, onTap: () => setState(() => _filter = null)),
                      _FilterChip(label: 'Chat', icon: Icons.chat_bubble_outline_rounded, active: _filter == ActivityCategory.chat,
                          color: const Color(0xFF2563EB), onTap: () => setState(() => _filter = ActivityCategory.chat)),
                      _FilterChip(label: 'Automations', icon: Icons.bolt_rounded, active: _filter == ActivityCategory.automation,
                          color: const Color(0xFFF59E0B), onTap: () => setState(() => _filter = ActivityCategory.automation)),
                      _FilterChip(label: 'Integrations', icon: Icons.link_rounded, active: _filter == ActivityCategory.integration,
                          color: const Color(0xFF2563EB), onTap: () => setState(() => _filter = ActivityCategory.integration)),
                      _FilterChip(label: 'System', icon: Icons.settings_outlined, active: _filter == ActivityCategory.system,
                          color: const Color(0xFF6B7280), onTap: () => setState(() => _filter = ActivityCategory.system)),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: events.isEmpty
                    ? const _EmptyState()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        children: grouped.entries.map((entry) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                child: Text(entry.key,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                                        color: Color(0xFF9CA3AF), letterSpacing: 0.5)),
                              ),
                              ...entry.value.map((event) => _EventTile(event: event, timeAgo: _timeAgo(event.timestamp))),
                            ],
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool active;
  final Color? color;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.active, required this.onTap, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF2563EB) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12, color: active ? Colors.white : (color ?? const Color(0xFF6B7280))),
              const SizedBox(width: 4),
            ],
            Text(label, style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w500,
                color: active ? Colors.white : const Color(0xFF6B7280))),
          ],
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final ActivityEvent event;
  final String timeAgo;
  const _EventTile({required this.event, required this.timeAgo});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 0.5),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4)],
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: event.color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(event.icon, size: 18, color: event.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF111827))),
                const SizedBox(height: 2),
                Text(event.description, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(timeAgo, style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
              const SizedBox(height: 4),
              _CategoryBadge(category: event.category),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final ActivityCategory category;
  const _CategoryBadge({required this.category});

  @override
  Widget build(BuildContext context) {
    final map = {
      ActivityCategory.chat: ('Chat', const Color(0xFFEFF6FF), const Color(0xFF2563EB)),
      ActivityCategory.automation: ('Auto', const Color(0xFFFEF3C7), const Color(0xFFF59E0B)),
      ActivityCategory.integration: ('Integ', const Color(0xFFECFDF5), const Color(0xFF059669)),
      ActivityCategory.system: ('System', const Color(0xFFF3F4F6), const Color(0xFF6B7280)),
    };
    final (label, bg, fg) = map[category]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64, height: 64,
            decoration: const BoxDecoration(color: Color(0xFFF3F4F6), shape: BoxShape.circle),
            child: const Icon(Icons.history_rounded, size: 32, color: Color(0xFF9CA3AF)),
          ),
          const SizedBox(height: 16),
          const Text('No activity yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF111827))),
          const SizedBox(height: 6),
          const Text('Events will appear here as you use the app', style: TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
        ],
      ),
    );
  }
}