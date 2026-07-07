import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../store/profile_store.dart';
import '../store/integration_store.dart';
import '../store/automation_store.dart';
import '../components/screen_header.dart';
import '../store/auth_store.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Consumer2<ProfileStore, IntegrationStore>(
      builder: (context, profileStore, integrationStore, _) {
        final profile = profileStore.profile;
        if (profile == null) {
          return const Scaffold(
            backgroundColor: Color(0xFFF9FAFB),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final connectedCount = integrationStore.connectedIds.length;
        final automationCount = Provider.of<AutomationStore>(context).automations
            .where((a) => a.enabled).length;

        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          body: Column(
            children: [
              const ScreenHeader(title: 'Settings', subtitle: 'Manage your account & preferences'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Profile card
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ProfileScreen())),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 4, offset: const Offset(0, 2))],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56, height: 56,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2563EB),
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: const Color(0xFF2563EB).withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 4))],
                              ),
                              child: Center(child: Text(profile.initials,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20))),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(profile.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF111827))),
                                  Text(profile.email, style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
                                  const SizedBox(height: 2),
                                  Text(profile.role, style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF))),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: Color(0xFF9CA3AF)),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Stats row
                    Row(
                      children: [
                        Expanded(child: _StatCard(icon: Icons.link_rounded, label: 'Integrations', value: '$connectedCount connected', color: const Color(0xFF2563EB))),
                        const SizedBox(width: 10),
                        Expanded(child: _StatCard(icon: Icons.bolt_rounded, label: 'Automations', value: '$automationCount active', color: const Color(0xFFF59E0B))),
                      ],
                    ),

                    const SizedBox(height: 20),
                    _SectionLabel('Preferences'),

                    _Card(children: [
                      _SwitchTile(
                        icon: Icons.notifications_outlined,
                        label: 'Notifications',
                        subtitle: 'Push alerts for events',
                        value: _notifications,
                        onChanged: (v) => setState(() => _notifications = v),
                      ),
                      const _Divider(),
                      _SwitchTile(
                        icon: Icons.dark_mode_outlined,
                        label: 'Dark Mode',
                        subtitle: 'Coming soon',
                        value: _darkMode,
                        onChanged: (v) => setState(() => _darkMode = v),
                      ),
                      const _Divider(),
                    ]),

                    const SizedBox(height: 16),
                    _SectionLabel('Support'),

                    _Card(children: [
                      _NavTile(icon: Icons.help_outline_rounded, label: 'Help & FAQ'),
                      const _Divider(),
                      _NavTile(icon: Icons.privacy_tip_outlined, label: 'Privacy Policy'),
                      const _Divider(),
                      _NavTile(icon: Icons.description_outlined, label: 'Terms of Service'),
                      const _Divider(),
                      _NavTile(icon: Icons.star_outline_rounded, label: 'Rate the app'),
                    ]),

                    const SizedBox(height: 16),

                    // Sign out
                    GestureDetector(
                      onTap: () async {
                        await context.read<AuthStore>().logout();
                        if (context.mounted) {
                          Navigator.of(context).pushReplacementNamed('/login');
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout_rounded, size: 18, color: Color(0xFFDC2626)),
                            SizedBox(width: 8),
                            Text('Sign out', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w600, fontSize: 15)),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Center(
                      child: Text('SmartAssist v1.0.0', style: TextStyle(fontSize: 12, color: Color(0xFFD1D5DB))),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF111827))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text.toUpperCase(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF9CA3AF), letterSpacing: 0.6)),
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: Color(0xFFF3F4F6), indent: 54);
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchTile({required this.icon, required this.label, required this.subtitle, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF6B7280)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF111827))),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF))),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged, activeThumbColor: const Color(0xFF2563EB), materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
        ],
      ),
    );
  }
}


class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  const _NavTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF6B7280)),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF111827)))),
          const Icon(Icons.chevron_right_rounded, size: 18, color: Color(0xFF9CA3AF)),
        ],
      ),
    );
  }
}