import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/automation.dart';
import '../store/automation_store.dart';
import '../store/activity_store.dart';
import '../models/activity_event.dart';
import '../components/create_automation_modal.dart';
import '../components/screen_header.dart';

class AutomationsScreen extends StatelessWidget {
  const AutomationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AutomationStore>(
      builder: (context, store, _) {
        final automations = store.automations;
        final activeCount = automations.where((a) => a.enabled).length;

        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          body: Column(
            children: [
              ScreenHeader(
                title: 'Automations',
                subtitle: '$activeCount active · ${automations.length} total',
                action: GestureDetector(
                  onTap: () => showCreateAutomationModal(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 16, color: Colors.white),
                        SizedBox(width: 4),
                        Text('New', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),

              Expanded(
                child: automations.isEmpty
                    ? const _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: automations.length,
                        itemBuilder: (_, i) => _AutomationCard(automation: automations[i]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AutomationCard extends StatelessWidget {
  final Automation automation;
  const _AutomationCard({required this.automation});

  String _timeAgo(DateTime? dt) {
    if (dt == null) return 'Never run';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: automation.enabled ? const Color(0xFFBFDBFE) : const Color(0xFFE5E7EB),
          width: automation.enabled ? 1.5 : 1,
        ),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: automation.enabled ? const Color(0xFFFEF3C7) : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.bolt_rounded, size: 20,
                      color: automation.enabled ? const Color(0xFFF59E0B) : const Color(0xFF9CA3AF)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(automation.name, style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF111827))),
                      const SizedBox(height: 6),
                      _TriggerActionRow(trigger: automation.trigger, action: automation.action),
                    ],
                  ),
                ),
                Consumer<AutomationStore>(
                  builder: (ctx, store, _) => Switch(
                    value: automation.enabled,
                    onChanged: (_) {
                      store.toggleEnabled(automation.id);
                      Provider.of<ActivityStore>(ctx, listen: false).log(
                        title: automation.enabled ? 'Automation paused' : 'Automation enabled',
                        description: '"${automation.name}"',
                        category: ActivityCategory.automation,
                        icon: Icons.bolt_rounded,
                        color: const Color(0xFFF59E0B),
                      );
                    },
                    activeThumbColor: const Color(0xFF2563EB),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFF3F4F6))),
            ),
            child: Row(
              children: [
                _StatChip(icon: Icons.history_rounded, label: 'Last run: ${_timeAgo(automation.lastRunAt)}'),
                const SizedBox(width: 8),
                _StatChip(icon: Icons.play_circle_outline_rounded, label: '${automation.runCount} runs'),
                const Spacer(),
                GestureDetector(
                  onTap: () => showCreateAutomationModal(context, existing: automation),
                  child: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF9CA3AF)),
                ),
                const SizedBox(width: 12),
                Consumer<AutomationStore>(
                  builder: (ctx, store, _) => GestureDetector(
                    onTap: () => _confirmDelete(ctx, store),
                    child: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFF9CA3AF)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, AutomationStore store) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete automation?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text('Remove "${automation.name}"? This cannot be undone.', style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              store.deleteAutomation(automation.id);
              Provider.of<ActivityStore>(context, listen: false).log(
                title: 'Automation deleted',
                description: '"${automation.name}" removed',
                category: ActivityCategory.automation,
                icon: Icons.bolt_rounded,
                color: const Color(0xFF6B7280),
              );
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Color(0xFFDC2626))),
          ),
        ],
      ),
    );
  }
}

class _TriggerActionRow extends StatelessWidget {
  final String trigger;
  final String action;
  const _TriggerActionRow({required this.trigger, required this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(child: _Pill(label: trigger, color: const Color(0xFFEDE9FE), textColor: const Color(0xFF6D28D9))),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: Icon(Icons.arrow_forward_rounded, size: 12, color: Color(0xFF9CA3AF)),
        ),
        Flexible(child: _Pill(label: action, color: const Color(0xFFDCFCE7), textColor: const Color(0xFF059669))),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  const _Pill({required this.label, required this.color, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: textColor)),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: const Color(0xFF9CA3AF)),
        const SizedBox(width: 3),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
      ],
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
            decoration: BoxDecoration(color: const Color(0xFFFEF3C7), shape: BoxShape.circle),
            child: const Icon(Icons.bolt_rounded, size: 32, color: Color(0xFFF59E0B)),
          ),
          const SizedBox(height: 16),
          const Text('No automations yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF111827))),
          const SizedBox(height: 6),
          const Text('Tap "New" to create your first automation', style: TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
        ],
      ),
    );
  }
}