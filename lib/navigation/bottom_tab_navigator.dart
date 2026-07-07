import 'package:flutter/material.dart';
import '../screens/chat_screen.dart';
import '../screens/automations_screen.dart';
import '../screens/integrations_screen.dart';
import '../screens/activity_screen.dart';
import '../screens/settings_screen.dart';

class _TabItem {
  final String name;
  final IconData icon;
  final Widget screen;
  const _TabItem(this.name, this.icon, this.screen);
}

final _tabs = [
  _TabItem('Chat', Icons.chat_bubble_outline_rounded, const ChatScreen()),
  _TabItem('Automations', Icons.bolt_outlined, const AutomationsScreen()),
  _TabItem('Integrations', Icons.link_rounded, const IntegrationsScreen()),
  _TabItem('Activity', Icons.show_chart_rounded, const ActivityScreen()),
  _TabItem('Settings', Icons.settings_outlined, const SettingsScreen()),
];

class BottomTabNavigator extends StatefulWidget {
  const BottomTabNavigator({super.key});

  @override
  State<BottomTabNavigator> createState() => _BottomTabNavigatorState();
}

class _BottomTabNavigatorState extends State<BottomTabNavigator> {
  int _activeIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

    void _onTabTapped(int index) {
    if (index == _activeIndex) return;
    
    _pageController.jumpToPage(index);

    setState(() {
      _activeIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Screen content with smooth page transitions
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _activeIndex = index;
                  });
                },
                children: _tabs.map((tab) => tab.screen).toList(),
              ),
            ),

            // Bottom tab bar with smooth animations
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE5E7EB)),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: List.generate(_tabs.length, (i) {
                      final tab = _tabs[i];
                      final isActive = i == _activeIndex;
                      
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => _onTabTapped(i),
                          behavior: HitTestBehavior.opaque,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? const Color(0xFFEFF6FF)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Animated icon with scale
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  height: isActive ? 28 : 24,
                                  width: isActive ? 28 : 24,
                                  child: Icon(
                                    tab.icon,
                                    size: isActive ? 24 : 22,
                                    color: isActive
                                        ? const Color(0xFF2563EB)
                                        : const Color(0xFF9CA3AF),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                // Animated text
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isActive
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: isActive
                                        ? const Color(0xFF2563EB)
                                        : const Color(0xFF9CA3AF),
                                  ),
                                  child: Text(tab.name),
                                ),
                                // Active indicator dot
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  margin: const EdgeInsets.only(top: 2),
                                  height: isActive ? 4 : 0,
                                  width: isActive ? 4 : 0,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF2563EB),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}