import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/automation.dart';
import '../store/automation_store.dart';
import '../store/activity_store.dart';
import '../models/activity_event.dart';

Future<void> showCreateAutomationModal(
  BuildContext context, {
  Automation? existing,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CreateAutomationModal(existing: existing),
  );
}

class _CreateAutomationModal extends StatefulWidget {
  final Automation? existing;
  const _CreateAutomationModal({this.existing});

  @override
  State<_CreateAutomationModal> createState() =>
      _CreateAutomationModalState();
}

class _CreateAutomationModalState extends State<_CreateAutomationModal> {
  late final TextEditingController _nameController;
  late String _selectedTrigger;
  late String _selectedAction;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existing?.name ?? '');
    _selectedTrigger =
        widget.existing?.trigger ?? automationTriggers.first;
    _selectedAction =
        widget.existing?.action ?? automationActions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _error = 'Please enter a name.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    final store =
        Provider.of<AutomationStore>(context, listen: false);
    final activityStore =
        Provider.of<ActivityStore>(context, listen: false);

    if (widget.existing != null) {
      store.updateAutomation(
        widget.existing!.id,
        name: _nameController.text.trim(),
        trigger: _selectedTrigger,
        action: _selectedAction,
      );
      activityStore.log(
        title: 'Automation updated',
        description: '"${_nameController.text.trim()}" was edited',
        category: ActivityCategory.automation,
        icon: Icons.bolt_rounded,
        color: const Color(0xFFF59E0B),
      );
    } else {
      store.addAutomation(Automation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        trigger: _selectedTrigger,
        action: _selectedAction,
        enabled: true,
        createdAt: DateTime.now(),
      ));
      activityStore.log(
        title: 'Automation created',
        description: '"${_nameController.text.trim()}" is now active',
        category: ActivityCategory.automation,
        icon: Icons.bolt_rounded,
        color: const Color(0xFFF59E0B),
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final isEdit = widget.existing != null;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.bolt_rounded,
                      size: 22, color: Color(0xFFF59E0B)),
                ),
                const SizedBox(width: 12),
                Text(
                  isEdit ? 'Edit Automation' : 'New Automation',
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827)),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Name
            _Label('Automation Name'),
            const SizedBox(height: 6),
            _InputBox(
              child: TextField(
                controller: _nameController,
                style: const TextStyle(
                    fontSize: 14, color: Color(0xFF111827)),
                decoration: const InputDecoration(
                  hintText: 'e.g. Weekly report to Slack',
                  hintStyle:
                      TextStyle(fontSize: 14, color: Color(0xFFD1D5DB)),
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Trigger
            _Label('When this happens (Trigger)'),
            const SizedBox(height: 6),
            _InputBox(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedTrigger,
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  borderRadius: BorderRadius.circular(10),
                  style: const TextStyle(
                      fontSize: 14, color: Color(0xFF111827)),
                  items: automationTriggers
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _selectedTrigger = v!),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Action
            _Label('Do this (Action)'),
            const SizedBox(height: 6),
            _InputBox(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedAction,
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  borderRadius: BorderRadius.circular(10),
                  style: const TextStyle(
                      fontSize: 14, color: Color(0xFF111827)),
                  items: automationActions
                      .map((a) => DropdownMenuItem(
                            value: a,
                            child: Text(a),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _selectedAction = v!),
                ),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFFDC2626))),
            ],

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(isEdit ? 'Save changes' : 'Create Automation',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151)));
  }
}

class _InputBox extends StatelessWidget {
  final Widget child;
  const _InputBox({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: child,
    );
  }
}