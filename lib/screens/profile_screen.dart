import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../store/profile_store.dart';
import '../store/activity_store.dart';
import '../models/activity_event.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  // Profile
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _bioCtrl;
  late TextEditingController _roleCtrl;
  bool _saving = false;
  bool _saved = false;

  // Password
  final _currentPassCtrl = TextEditingController();
  final _newPassCtrl     = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew     = true;
  bool _obscureConfirm = true;
  bool _savingPass = false;
  bool _savedPass  = false;
  String? _currentPassError;
  String? _newPassError;
  String? _confirmPassError;

  static const _mockPassword = 'password123';

  @override
  void initState() {
    super.initState();
    final p = Provider.of<ProfileStore>(context, listen: false).profile;
    _nameCtrl  = TextEditingController(text: p?.name ?? '');
    _emailCtrl = TextEditingController(text: p?.email ?? '');
    _bioCtrl   = TextEditingController(text: p?.bio ?? '');
    _roleCtrl  = TextEditingController(text: p?.role ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _bioCtrl.dispose();  _roleCtrl.dispose();
    _currentPassCtrl.dispose(); _newPassCtrl.dispose(); _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() { _saving = true; _saved = false; });
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Provider.of<ProfileStore>(context, listen: false).update(
      name: _nameCtrl.text.trim(), email: _emailCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),   role: _roleCtrl.text.trim(),
    );
    Provider.of<ActivityStore>(context, listen: false).log(
      title: 'Profile updated', description: 'Your profile was saved',
      category: ActivityCategory.system, icon: Icons.person_rounded,
      color: const Color(0xFF2563EB),
    );
    setState(() { _saving = false; _saved = true; });
  }

  Future<void> _savePassword() async {
    setState(() { _currentPassError = null; _newPassError = null; _confirmPassError = null; });
    bool ok = true;

    if (_currentPassCtrl.text.isEmpty) {
      setState(() => _currentPassError = 'Enter your current password'); ok = false;
    } else if (_currentPassCtrl.text != _mockPassword) {
      setState(() => _currentPassError = 'Current password is incorrect'); ok = false;
    }

    final str = _strength(_newPassCtrl.text);
    if (_newPassCtrl.text.isEmpty) {
      setState(() => _newPassError = 'Enter a new password'); ok = false;
    } else if (str == _PS.weak) {
      setState(() => _newPassError = 'Password is too weak'); ok = false;
    } else if (_newPassCtrl.text == _currentPassCtrl.text) {
      setState(() => _newPassError = 'Must differ from current password'); ok = false;
    }

    if (_confirmPassCtrl.text.isEmpty) {
      setState(() => _confirmPassError = 'Confirm your new password'); ok = false;
    } else if (_confirmPassCtrl.text != _newPassCtrl.text) {
      setState(() => _confirmPassError = 'Passwords do not match'); ok = false;
    }

    if (!ok) return;
    setState(() { _savingPass = true; _savedPass = false; });
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    Provider.of<ActivityStore>(context, listen: false).log(
      title: 'Password changed', description: 'Account password updated',
      category: ActivityCategory.system, icon: Icons.lock_rounded,
      color: const Color(0xFF059669),
    );
    _currentPassCtrl.clear(); _newPassCtrl.clear(); _confirmPassCtrl.clear();
    setState(() { _savingPass = false; _savedPass = true; });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _savedPass = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileStore>(builder: (ctx, store, _) {
      final p = store.profile;
      if (p == null) {
        return const Scaffold(
          backgroundColor: Color(0xFFF5F7FF),
          body: Center(child: CircularProgressIndicator()),
        );
      }
      return DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F7FF),
          appBar: AppBar(
            backgroundColor: Colors.white, elevation: 0, surfaceTintColor: Colors.white,
            leading: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Color(0xFF111827)),
            ),
            title: const Text('Profile', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF111827))),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(49),
              child: Column(children: [
                Container(height: 1, color: const Color(0xFFE5E7EB)),
                TabBar(
                  indicatorColor: const Color(0xFF2563EB), indicatorWeight: 2.5,
                  labelColor: const Color(0xFF2563EB), unselectedLabelColor: const Color(0xFF9CA3AF),
                  labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  unselectedLabelStyle: const TextStyle(fontSize: 14),
                  tabs: const [Tab(text: 'Personal Info'), Tab(text: 'Security')],
                ),
              ]),
            ),
          ),
          body: TabBarView(children: [

            // ── TAB 1: Personal Info ─────────────────────────────────────
            SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                _Avatar(initials: p.initials, role: p.role),
                const SizedBox(height: 28),
                _Section(title: 'Personal Info', children: [
                  _Field(label: 'Full Name',   ctrl: _nameCtrl,  hint: 'Jane Doe',           icon: Icons.person_outline_rounded),
                  _Field(label: 'Email',        ctrl: _emailCtrl, hint: 'you@example.com',    icon: Icons.mail_outline_rounded, type: TextInputType.emailAddress),
                  _Field(label: 'Job Role',     ctrl: _roleCtrl,  hint: 'e.g. Product Mgr',  icon: Icons.work_outline_rounded),
                  _Field(label: 'Bio',          ctrl: _bioCtrl,   hint: 'Write a short bio…', icon: Icons.notes_rounded, maxLines: 3),
                ]),
                const SizedBox(height: 24),
                _Btn(label: _saved ? 'Saved!' : 'Save changes', loading: _saving,
                    success: _saved, icon: _saved ? Icons.check_rounded : Icons.save_rounded,
                    onTap: _saveProfile),
                const SizedBox(height: 24),
              ]),
            ),

            // ── TAB 2: Security / Password ───────────────────────────────
            SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // Security banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(children: [
                    Container(width: 38, height: 38,
                      decoration: BoxDecoration(color: const Color(0xFF10B981).withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.shield_outlined, size: 20, color: Color(0xFF2563EB)),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Keep your account secure', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF065F46))),
                      SizedBox(height: 2),
                      Text('Use 12+ characters with numbers, uppercase & symbols.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF047857), height: 1.4)),
                    ])),
                  ]),
                ),

                const SizedBox(height: 22),

                // Current password
                _Section(title: 'Current Password', children: [
                  _PField(label: 'Current password', ctrl: _currentPassCtrl,
                      icon: Icons.lock_outline_rounded, obscure: _obscureCurrent,
                      onToggle: () => setState(() => _obscureCurrent = !_obscureCurrent),
                      onChanged: (_) => setState(() => _currentPassError = null)),
                ]),
                if (_currentPassError != null) _Err(_currentPassError!),

                const SizedBox(height: 16),

                // New password + strength bar
                _Section(title: 'New Password', children: [
                  _PField(label: 'New password', ctrl: _newPassCtrl,
                      icon: Icons.lock_reset_rounded, obscure: _obscureNew,
                      onToggle: () => setState(() => _obscureNew = !_obscureNew),
                      onChanged: (_) => setState(() => _newPassError = null)),
                ]),
                if (_newPassCtrl.text.isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 8),
                      child: _StrengthBar(password: _newPassCtrl.text)),
                if (_newPassError != null) _Err(_newPassError!),

                const SizedBox(height: 16),

                // Confirm password
                _Section(title: 'Confirm Password', children: [
                  _PField(
                    label: 'Confirm new password', ctrl: _confirmPassCtrl,
                    icon: Icons.check_circle_outline_rounded, obscure: _obscureConfirm,
                    onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    onChanged: (_) => setState(() => _confirmPassError = null),
                    trailIcon: _confirmPassCtrl.text.isNotEmpty
                        ? Icon(
                            _confirmPassCtrl.text == _newPassCtrl.text
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            size: 18,
                            color: _confirmPassCtrl.text == _newPassCtrl.text
                                ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          )
                        : null,
                  ),
                ]),
                if (_confirmPassError != null) _Err(_confirmPassError!),

                const SizedBox(height: 24),

                _Btn(
                  label: _savedPass ? 'Password updated!' : 'Update password',
                  loading: _savingPass, success: _savedPass,
                  icon: _savedPass ? Icons.check_rounded : Icons.lock_rounded,
                  onTap: _savePassword, color: const Color(0xFF2563EB),
                ),

                const SizedBox(height: 20),

                // Requirements card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [
                      Icon(Icons.checklist_rounded, size: 15, color: Color(0xFF6B7280)),
                      SizedBox(width: 6),
                      Text('Password requirements', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF374151))),
                    ]),
                    const SizedBox(height: 10),
                    ...[
                      (Icons.straighten_rounded,  '8 or more characters (12+ recommended)'),
                      (Icons.title_rounded,        'At least one uppercase letter (A–Z)'),
                      (Icons.pin_rounded,          'At least one number (0–9)'),
                      (Icons.tag_rounded,          'At least one symbol  (!@#%^&*)'),
                    ].map((r) => Padding(padding: const EdgeInsets.only(bottom: 5),
                        child: Row(children: [
                          Icon(r.$1, size: 14, color: const Color(0xFF9CA3AF)),
                          const SizedBox(width: 8),
                          Text(r.$2, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                        ]))),
                  ]),
                ),

                const SizedBox(height: 24),
              ]),
            ),

          ]),
        ),
      );
    });
  }
}

// ─── Password strength ────────────────────────────────────────────────────────
enum _PS { none, weak, fair, good, strong }

_PS _strength(String p) {
  if (p.isEmpty) return _PS.none;
  int s = 0;
  if (p.length >= 8)  s++;
  if (p.length >= 12) s++;
  if (p.contains(RegExp(r'[A-Z]')))            s++;
  if (p.contains(RegExp(r'[0-9]')))            s++;
  if (p.contains(RegExp(r'[!@#%^&*(),.?]')))  s++;
  if (s <= 1) return _PS.weak;
  if (s <= 3) return _PS.fair;
  if (s == 4) return _PS.good;
  return _PS.strong;
}

class _StrengthBar extends StatelessWidget {
  final String password;
  const _StrengthBar({required this.password});

  @override
  Widget build(BuildContext context) {
    final str = _strength(password);
    final filled = switch (str) { _PS.weak=>1, _PS.fair=>2, _PS.good=>3, _PS.strong=>4, _=>0 };
    final color  = switch (str) {
      _PS.weak   => const Color(0xFFEF4444),
      _PS.fair   => const Color(0xFFF59E0B),
      _PS.good   => const Color(0xFF3B82F6),
      _PS.strong => const Color(0xFF10B981),
      _          => Colors.transparent,
    };
    final label = switch (str) {
      _PS.weak   => 'Weak — add numbers & symbols',
      _PS.fair   => 'Fair — add uppercase letters',
      _PS.good   => 'Good — almost secure!',
      _PS.strong => 'Strong password',
      _          => '',
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: List.generate(4, (i) => Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut,
            height: 6, margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
            decoration: BoxDecoration(
              color: i < filled ? color : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ))),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          _Req('8+ chars',  password.length >= 8),
          _Req('12+ chars', password.length >= 12),
          _Req('Uppercase', password.contains(RegExp(r'[A-Z]'))),
          _Req('Number',    password.contains(RegExp(r'[0-9]'))),
          _Req('Symbol',    password.contains(RegExp(r'[!@#%^&*]'))),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          AnimatedContainer(duration: const Duration(milliseconds: 250),
              width: 8, height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          AnimatedDefaultTextStyle(duration: const Duration(milliseconds: 200),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
              child: Text(label)),
        ]),
      ]),
    );
  }
}

class _Req extends StatelessWidget {
  final String label;
  final bool met;
  const _Req(this.label, this.met);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: met ? const Color(0xFF10B981).withValues(alpha: 0.1) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: met ? const Color(0xFF10B981).withValues(alpha: 0.4) : const Color(0xFFE5E7EB)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(met ? Icons.check_circle_rounded : Icons.circle_outlined, size: 11,
            color: met ? const Color(0xFF10B981) : const Color(0xFFD1D5DB)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11,
            color: met ? const Color(0xFF10B981) : const Color(0xFF9CA3AF),
            fontWeight: met ? FontWeight.w600 : FontWeight.normal)),
      ]),
    );
  }
}

// ─── Shared widgets ───────────────────────────────────────────────────────────
class _Avatar extends StatelessWidget {
  final String initials, role;
  const _Avatar({required this.initials, required this.role});

  @override
  Widget build(BuildContext context) => Center(child: Column(children: [
    Stack(children: [
      Container(width: 90, height: 90,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: const Color(0xFF2563EB).withValues(alpha: 0.35), blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: Center(child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 30))),
      ),
      Positioned(right: 0, bottom: 0,
        child: Container(width: 28, height: 28,
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE5E7EB)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 4)]),
          child: const Icon(Icons.camera_alt_rounded, size: 14, color: Color(0xFF6B7280)),
        ),
      ),
    ]),
    const SizedBox(height: 8),
    Text(role, style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
  ]));
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF9CA3AF), letterSpacing: 0.8)),
    const SizedBox(height: 8),
    Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(children: List.generate(children.length * 2 - 1, (i) {
        if (i.isOdd) return const Divider(height: 1, color: Color(0xFFF3F4F6), indent: 16);
        return children[i ~/ 2];
      })),
    ),
  ]);
}

class _Field extends StatelessWidget {
  final String label, hint;
  final TextEditingController ctrl;
  final IconData icon;
  final TextInputType type;
  final int maxLines;
  const _Field({required this.label, required this.ctrl, required this.hint,
      required this.icon, this.type = TextInputType.text, this.maxLines = 1});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 16), child: Icon(icon, size: 18, color: const Color(0xFF9CA3AF))),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF9CA3AF))),
        TextField(controller: ctrl, keyboardType: type, maxLines: maxLines,
          style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
          decoration: InputDecoration(hintText: hint,
              hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFD1D5DB)),
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
              border: InputBorder.none, isDense: true)),
        const SizedBox(height: 4),
      ])),
    ]),
  );
}

class _PField extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final IconData icon;
  final bool obscure;
  final VoidCallback onToggle;
  final ValueChanged<String>? onChanged;
  final Widget? trailIcon;
  const _PField({required this.label, required this.ctrl, required this.icon,
      required this.obscure, required this.onToggle, this.onChanged, this.trailIcon});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(children: [
      Padding(padding: const EdgeInsets.only(top: 10), child: Icon(icon, size: 18, color: const Color(0xFF9CA3AF))),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF9CA3AF))),
        Row(children: [
          Expanded(child: TextField(controller: ctrl, obscureText: obscure, onChanged: onChanged,
            style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
            decoration: const InputDecoration(hintText: 'Enter password',
                hintStyle: TextStyle(fontSize: 14, color: Color(0xFFD1D5DB)),
                contentPadding: EdgeInsets.symmetric(vertical: 6),
                border: InputBorder.none, isDense: true))),
          if (trailIcon != null) ...[const SizedBox(width: 4), trailIcon!],
          GestureDetector(onTap: onToggle,
            child: Padding(padding: const EdgeInsets.only(left: 8),
              child: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 17, color: const Color(0xFFADB5C6)))),
        ]),
        const SizedBox(height: 4),
      ])),
    ]),
  );
}

class _Err extends StatelessWidget {
  final String msg;
  const _Err(this.msg);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, left: 4),
    child: Row(children: [
      const Icon(Icons.error_outline_rounded, size: 13, color: Color(0xFFEF4444)),
      const SizedBox(width: 5),
      Flexible(child: Text(msg, style: const TextStyle(fontSize: 12, color: Color(0xFFEF4444)))),
    ]),
  );
}

class _Btn extends StatelessWidget {
  final String label;
  final bool loading, success;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  const _Btn({required this.label, required this.loading, required this.success,
      required this.icon, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final bg = success ? const Color(0xFF059669) : (color ?? const Color(0xFF2563EB));
    return SizedBox(
      width: double.infinity, height: 52,
      child: AnimatedContainer(duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [bg, Color.fromARGB(255, (bg.r * 255.0).round(), (bg.g * 255.0).round(), ((bg.b * 255.0).round() + 30).clamp(0, 255))]),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: bg.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 4))],
        ),
        child: Material(color: Colors.transparent,
          child: InkWell(borderRadius: BorderRadius.circular(14),
            onTap: loading ? null : onTap,
            child: Center(child: loading
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(icon, size: 18, color: Colors.white), const SizedBox(width: 8),
                    Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
                  ])),
          ),
        ),
      ),
    );
  }
}