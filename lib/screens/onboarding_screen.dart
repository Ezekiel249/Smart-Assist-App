import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../store/app_store.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  int _currentPage = 0;

  final List<OnboardingPage> pages = [
    OnboardingPage(
      title: 'Welcome to SmartAssist',
      description:
          'Your intelligent automation and integration companion. Streamline your workflow and connect your favorite tools seamlessly.',
      icon: Icons.smart_toy_rounded,
      backgroundColor: const Color(0xFF2563EB),
      accentColor: const Color(0xFF3B82F6),
    ),
    OnboardingPage(
      title: 'Intelligent Chat',
      description:
          'Interact with your AI assistant powered by advanced automation capabilities. Get instant responses and smart suggestions tailored to your needs.',
      icon: Icons.chat_rounded,
      backgroundColor: const Color(0xFF7C3AED),
      accentColor: const Color(0xFF8B5CF6),
    ),
    OnboardingPage(
      title: 'Smart Automations',
      description:
          'Create powerful automation workflows without any coding. Automate repetitive tasks and save hours of manual work every week.',
      icon: Icons.bolt_rounded,
      backgroundColor: const Color(0xFF059669),
      accentColor: const Color(0xFF10B981),
    ),
    OnboardingPage(
      title: 'Seamless Integrations',
      description:
          'Connect all your tools in one place. Integrate with popular apps and services to create a unified workspace for maximum productivity.',
      icon: Icons.integration_instructions_rounded,
      backgroundColor: const Color(0xFFDC2626),
      accentColor: const Color(0xFFEF4444),
    ),
    OnboardingPage(
      title: 'Activity Tracking',
      description:
          'Monitor all your actions and automations in real-time. Get detailed insights and analytics to optimize your workflow continuously.',
      icon: Icons.trending_up_rounded,
      backgroundColor: const Color(0xFFEA580C),
      accentColor: const Color(0xFFF97316),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _navigateToLogin();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _navigateToLogin() {
    context.read<AppStore>().completeOnboarding();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  void _skipOnboarding() {
    context.read<AppStore>().completeOnboarding();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
              _fadeController.forward(from: 0.0);
              _slideController.forward(from: 0.0);
            },
            itemCount: pages.length,
            itemBuilder: (context, index) {
              return OnboardingPageWidget(
                page: pages[index],
                fadeAnimation: _fadeController,
                slideAnimation: _slideController,
              );
            },
          ),
          // Header with Skip button
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Progress indicator
                    Text(
                      '${_currentPage + 1}/${pages.length}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    // Skip button
                    TextButton(
                      onPressed: _skipOnboarding,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Bottom navigation and dots
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    // Dot indicators
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          pages.length,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 6.0),
                            width: _currentPage == index ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentPage == index
                                  ? pages[_currentPage].backgroundColor
                                  : const Color(0xFFD1D5DB),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Navigation buttons
                    Row(
                      children: [
                        // Previous button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _currentPage > 0 ? _previousPage : null,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(
                                color: _currentPage > 0
                                    ? const Color(0xFFE5E7EB)
                                    : const Color(0xFFF3F4F6),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Back',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: _currentPage > 0
                                    ? const Color(0xFF374151)
                                    : const Color(0xFFD1D5DB),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Next/Get Started button
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  pages[_currentPage].backgroundColor,
                                  pages[_currentPage].accentColor,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: pages[_currentPage]
                                      .backgroundColor
                                      .withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _nextPage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                _currentPage == pages.length - 1
                                    ? 'Get Started'
                                    : 'Next',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPage {
  final String title;
  final String description;
  final IconData icon;
  final Color backgroundColor;
  final Color accentColor;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.backgroundColor,
    required this.accentColor,
  });
}

class OnboardingPageWidget extends StatelessWidget {
  final OnboardingPage page;
  final AnimationController fadeAnimation;
  final AnimationController slideAnimation;

  const OnboardingPageWidget({
    super.key,
    required this.page,
    required this.fadeAnimation,
    required this.slideAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: fadeAnimation, curve: Curves.easeIn),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, 0.2),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: slideAnimation, curve: Curves.easeOutCubic),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                page.backgroundColor.withValues(alpha: 0.05),
                page.accentColor.withValues(alpha: 0.08),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Icon
                ScaleTransition(
                  scale: Tween<double>(begin: 0.5, end: 1.0).animate(
                    CurvedAnimation(
                      parent: slideAnimation,
                      curve: const Interval(0.2, 1.0, curve: Curves.elasticOut),
                    ),
                  ),
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          page.backgroundColor.withValues(alpha: 0.2),
                          page.accentColor.withValues(alpha: 0.15),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(60),
                      boxShadow: [
                        BoxShadow(
                          color: page.backgroundColor.withValues(alpha: 0.2),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        page.icon,
                        size: 80,
                        color: page.backgroundColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                // Title
                Text(
                  page.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                // Description
                Text(
                  page.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF6B7280),
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
