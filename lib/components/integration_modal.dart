import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/integration_def.dart';
import '../store/integration_store.dart';
import '../store/activity_store.dart';
import '../models/activity_event.dart';

Future<void> showIntegrationModal(
  BuildContext context,
  IntegrationDef def,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _IntegrationModal(def: def),
  );
}

class _IntegrationModal extends StatefulWidget {
  final IntegrationDef def;
  const _IntegrationModal({required this.def});

  @override
  State<_IntegrationModal> createState() => _IntegrationModalState();
}

class _IntegrationModalState extends State<_IntegrationModal> {
  late final Map<String, TextEditingController> _controllers;
  final Map<String, bool> _obscured = {};
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final store =
        Provider.of<IntegrationStore>(context, listen: false);
    final existing = store.getCredentials(widget.def.id) ?? {};

    _controllers = {
      for (final f in widget.def.fields)
        f.key: TextEditingController(text: existing[f.key] ?? ''),
    };
    for (final f in widget.def.fields) {
      if (f.obscure) _obscured[f.key] = true;
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _connect() async {
    final empty = widget.def.fields
        .where((f) => _controllers[f.key]!.text.trim().isEmpty)
        .map((f) => f.label)
        .toList();

    if (empty.isNotEmpty) {
      setState(() => _error = '${empty.first} is required.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    // Simulate async connection
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final credentials = {
      for (final f in widget.def.fields)
        f.key: _controllers[f.key]!.text.trim(),
    };

    Provider.of<IntegrationStore>(context, listen: false)
        .connect(widget.def.id, credentials);

    // Log to activity
    Provider.of<ActivityStore>(context, listen: false).log(
      title: '${widget.def.name} connected',
      description:
          '${credentials[widget.def.fields.first.key]} linked successfully',
      category: ActivityCategory.integration,
      icon: widget.def.icon,
      color: widget.def.color,
    );

    if (mounted) Navigator.of(context).pop();
  }

  void _disconnect() {
    Provider.of<IntegrationStore>(context, listen: false)
        .disconnect(widget.def.id);
    Provider.of<ActivityStore>(context, listen: false).log(
      title: '${widget.def.name} disconnected',
      description: 'Integration removed',
      category: ActivityCategory.integration,
      icon: widget.def.icon,
      color: const Color(0xFF6B7280),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = context
        .watch<IntegrationStore>()
        .isConnected(widget.def.id);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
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

            // Icon + name
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: widget.def.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(widget.def.icon,
                      size: 24, color: widget.def.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.def.name,
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111827))),
                      Text(widget.def.category,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF6B7280))),
                    ],
                  ),
                ),
                if (isConnected)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Connected',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF059669))),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Description
            Text(widget.def.description,
                style: const TextStyle(
                    fontSize: 13, color: Color(0xFF6B7280), height: 1.5)),

            // Capabilities chips
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.def.capabilities
                  .map((c) => _CapabilityChip(label: c))
                  .toList(),
            ),

            const SizedBox(height: 20),
            const Divider(color: Color(0xFFF3F4F6)),
            const SizedBox(height: 16),

            // Fields
            ...widget.def.fields.map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _FieldInput(
                  field: field,
                  controller: _controllers[field.key]!,
                  obscured: _obscured[field.key] ?? false,
                  onToggleObscure: field.obscure
                      ? () => setState(() =>
                          _obscured[field.key] =
                              !(_obscured[field.key] ?? true))
                      : null,
                ),
              );
            }),

            // Error
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_error!,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFFDC2626))),
              ),

            // Buttons
            Row(
              children: [
                if (isConnected)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _disconnect,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFFECACA)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Disconnect',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                if (isConnected) const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _connect,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          const Color(0xFF2563EB).withValues(alpha: 0.6),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding:
                          const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            isConnected ? 'Update credentials' : 'Connect',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CapabilityChip extends StatelessWidget {
  final String label;
  const _CapabilityChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: const TextStyle(
              fontSize: 12, color: Color(0xFF374151))),
    );
  }
}

class _FieldInput extends StatelessWidget {
  final IntegrationField field;
  final TextEditingController controller;
  final bool obscured;
  final VoidCallback? onToggleObscure;

  const _FieldInput({
    required this.field,
    required this.controller,
    required this.obscured,
    this.onToggleObscure,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(field.label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151))),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscured,
            keyboardType: field.keyboardType,
            style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
            decoration: InputDecoration(
              hintText: field.hint,
              hintStyle: const TextStyle(
                  fontSize: 13, color: Color(0xFFD1D5DB)),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              border: InputBorder.none,
              suffixIcon: onToggleObscure != null
                  ? GestureDetector(
                      onTap: onToggleObscure,
                      child: Icon(
                        obscured
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                        color: const Color(0xFF9CA3AF),
                      ),
                    )
                  : null,
            ),
          ),
        ),
        if (field.helperText != null) ...[
          const SizedBox(height: 4),
          Text(field.helperText!,
              style: const TextStyle(
                  fontSize: 11, color: Color(0xFF9CA3AF), height: 1.4)),
        ],
      ],
    );
  }
}