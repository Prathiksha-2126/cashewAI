import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/scan_crop_screen.dart';
import 'screens/diagnosis_screen.dart';
import 'screens/pest_alert_screen.dart';
import 'screens/ai_saathi_screen.dart';
import 'screens/baazar_bhav_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/weather_screen.dart';
import 'screens/water_tracker_screen.dart';
import 'screens/forum_screen.dart';
import 'providers/app_provider.dart';
import 'providers/speech_provider.dart';
import 'providers/weather_provider.dart';
import 'providers/water_tracker_provider.dart';
import 'widgets/app_bar.dart';
import 'widgets/bottom_navigation.dart';
import 'services/app_init_service.dart';
import 'services/performance_service.dart';
import 'services/navigation_service.dart';
import 'services/theme_service.dart';
import 'utils/error_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    if (!kIsWeb) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    print('Firebase not configured yet: $e');
  }
    
  // Initialize app services
  try {
    await AppInitService.initializeApp();
    PerformanceService.optimizeApp();
    await PerformanceService.warmupApp();
  } catch (e) {
    // Continue even if initialization fails
    ErrorHandler.handleError('App initialization failed: $e');
  }
  
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const CashewAIApp());
}


class CashewAIApp extends StatelessWidget {
  const CashewAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => SpeechProvider()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider(create: (_) => WaterTrackerProvider()),
      ],
      child: MaterialApp(
        navigatorKey: NavigationService.navigatorKey,
        title: 'CashewAI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/splash',
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          physics: const BouncingScrollPhysics(),
        ),
        builder: (context, child) {
          // Global error boundary
          ErrorWidget.builder = (FlutterErrorDetails errorDetails) {
            return ErrorHandler.errorWidget(
              'An unexpected error occurred',
              onRetry: () {
                // Navigate to home on error
                NavigationService.clearAndNavigate('/home');
              },
            );
          };
          return child!;
        },
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const MainShell(),
          '/scan': (context) => const ScanCropScreen(),
          '/diagnosis': (context) => const DiagnosisScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/pest-alert': (context) => const PestAlertScreen(),
          '/pest-alerts': (context) => const PestAlertScreen(),
          '/market-price': (context) => const BaazarBhavScreen(),
          '/ai-saathi': (context) => const AiSaathiScreen(),
          '/weather': (context) => const WeatherScreen(),
          '/water-tracker': (context) => const WaterTrackerScreen(),
          '/forum': (context) => const ForumScreen(),
        },
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    PestAlertScreen(),
    AiSaathiScreen(),
    BaazarBhavScreen(),
  ];

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  static _MainShellState? of(BuildContext context) {
    return context.findAncestorStateOfType<_MainShellState>();
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size for responsive layout
    final screenWidth = MediaQuery.of(context).size.width;
    final maxContentWidth = screenWidth > 800 ? 600.0 : double.infinity;
    
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: Column(
            children: [
              // App bar with profile
              CashewAppBar(
                title: _getScreenTitle(),
                subtitle: _getScreenSubtitle(),
              ),
              
              // Main content
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _screens[_currentIndex],
                ),
              ),
              
              // Bottom navigation
              CashewBottomNavigation(
                currentIndex: _currentIndex,
                onTap: _onTabTapped,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getScreenTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Subhprabhat, Ganesh 🌾';
      case 1:
        return 'Pest Alerts';
      case 2:
        return 'AI Saathi';
      case 3:
        return 'Market Prices';
      default:
        return 'CashewAI';
    }
  }

  String? _getScreenSubtitle() {
    switch (_currentIndex) {
      case 0:
        return 'Your farm dashboard';
      case 1:
        return 'Current status of your cashew grove';
      case 2:
        return 'Your farming companion';
      case 3:
        return 'Real-time market insights';
      default:
        return null;
    }
  }
}

