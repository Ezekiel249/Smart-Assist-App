import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'store/auth_store.dart';
import 'store/chat_store.dart';
import 'store/integration_store.dart';
import 'store/automation_store.dart';
import 'store/activity_store.dart';
import 'store/profile_store.dart';
import 'store/app_store.dart';
import 'services/storage_service.dart';
import 'repositories/local_repository.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'navigation/bottom_tab_navigator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStore()..init()),
        ChangeNotifierProvider(create: (_) => AuthStore()..init()),
        
        // Repositories depend on AuthStore (User ID)
        ProxyProvider<AuthStore, LocalUserRepository>(
          update: (_, auth, previous) => LocalUserRepository(auth.userId ?? 'anonymous'),
        ),
        ProxyProvider<AuthStore, LocalActivityRepository>(
          update: (_, auth, previous) => LocalActivityRepository(auth.userId ?? 'anonymous'),
        ),
        ProxyProvider<AuthStore, LocalAutomationRepository>(
          update: (_, auth, previous) => LocalAutomationRepository(auth.userId ?? 'anonymous'),
        ),
        ProxyProvider<AuthStore, LocalChatRepository>(
          update: (_, auth, previous) => LocalChatRepository(auth.userId ?? 'anonymous'),
        ),

        // Stores depend on their Repositories
        ChangeNotifierProxyProvider<LocalChatRepository, ChatStore>(
          create: (_) => ChatStore(LocalChatRepository('anonymous')),
          update: (_, repo, previous) => ChatStore(repo),
        ),
        ChangeNotifierProvider(create: (_) => IntegrationStore()),
        ChangeNotifierProxyProvider<LocalAutomationRepository, AutomationStore>(
          create: (_) => AutomationStore(LocalAutomationRepository('anonymous')),
          update: (_, repo, previous) => AutomationStore(repo),
        ),
        ChangeNotifierProxyProvider<LocalActivityRepository, ActivityStore>(
          create: (_) => ActivityStore(LocalActivityRepository('anonymous')),
          update: (_, repo, previous) => ActivityStore(repo),
        ),
        ChangeNotifierProxyProvider<LocalUserRepository, ProfileStore>(
          create: (_) => ProfileStore(LocalUserRepository('anonymous')),
          update: (_, repo, previous) => ProfileStore(repo),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartAssist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF2563EB),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/onboarding': (_) => const OnboardingScreen(),
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const BottomTabNavigator(),
      },
    );
  }
}