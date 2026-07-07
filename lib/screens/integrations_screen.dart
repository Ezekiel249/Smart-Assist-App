import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/integration_def.dart';
import '../store/integration_store.dart';
import '../components/integration_modal.dart';
import '../components/screen_header.dart';

class IntegrationsScreen extends StatefulWidget {
  const IntegrationsScreen({super.key});

  @override
  State<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends State<IntegrationsScreen> {
  String _selectedCategory = 'All';

  List<String> get _categories {
    final cats = allIntegrations.map((i) => i.category).toSet().toList()
      ..sort();
    return ['All', ...cats];
  }

  List<IntegrationDef> _filtered(List<String> connectedIds) {
    return allIntegrations.where((i) {
      if (_selectedCategory != 'All' && i.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        final aConnected = connectedIds.contains(a.id) ? 0 : 1;
        final bConnected = connectedIds.contains(b.id) ? 0 : 1;
        return aConnected.compareTo(bConnected);
      });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<IntegrationStore>(
      builder: (context, store, _) {
        final connectedIds = store.connectedIds;
        final filtered = _filtered(connectedIds);

        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          body: Column(
            children: [
              ScreenHeader(
                title: 'Integrations',
                subtitle:
                    '${connectedIds.length} of ${allIntegrations.length} connected',
              ),

              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final isActive = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8, bottom: 5, top: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isActive ? const Color(0xFF2563EB) : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(cat, style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500,
                            color: isActive ? Colors.white : const Color(0xFF6B7280),
                          )),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              if (connectedIds.isNotEmpty)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF059669)),
                      const SizedBox(width: 8),
                      Text(
                        '${connectedIds.length} integration${connectedIds.length > 1 ? "s" : ""} active',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF065F46)),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final def = filtered[i];
                    final connected = store.isConnected(def.id);
                    return _IntegrationCard(def: def, connected: connected,
                      onTap: () => showIntegrationModal(context, def));
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _IntegrationCard extends StatelessWidget {
  final IntegrationDef def;
  final bool connected;
  final VoidCallback onTap;
  const _IntegrationCard({required this.def, required this.connected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: connected ? const Color(0xFFA7F3D0) : const Color(0xFFE5E7EB),
            width: connected ? 1.5 : 1,
          ),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(color: def.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(def.icon, size: 22, color: def.color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(def.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF111827))),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(4)),
                        child: Text(def.category, style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280), fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(def.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280), height: 1.4)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: connected ? const Color(0xFFD1FAE5) : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(connected ? 'Connected' : 'Connect',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                          color: connected ? const Color(0xFF059669) : const Color(0xFF2563EB))),
                ),
                const SizedBox(height: 4),
                const Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFFD1D5DB)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}