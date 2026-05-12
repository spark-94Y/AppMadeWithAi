import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/quest_model.dart';
import 'models/ritual_model.dart';
import 'models/vitality_model.dart';
import 'models/log_model.dart';
import 'providers/quest_provider.dart';
import 'providers/ritual_provider.dart';
import 'providers/vitality_provider.dart';
import 'providers/log_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'models/user_model.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';
import 'services/notification_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set up a robust error UI immediately
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF13111C),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.bug_report, color: Colors.redAccent, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'INITIALIZATION ERROR',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    details.exception.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 11, fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  };

  runApp(const AppInitializer());
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _initialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    try {
      // 1. System Setups
      GoogleFonts.config.allowRuntimeFetching = true;
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

      // 2. Initializing Hive
      await Hive.initFlutter();

      // 3. Registering Adapters with ID collision safety
      // Register Enums FIRST
      if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(QuestDifficultyAdapter()); // ID 0
      if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(LogEntryTypeAdapter());   // ID 5
      
      // Register Classes
      if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(QuestAdapter());          // ID 1
      if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(RitualAdapter());         // ID 2
      if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(VitalityDataAdapter());   // ID 3
      if (!Hive.isAdapterRegistered(6)) Hive.registerAdapter(LogEntryAdapter());       // ID 6
      if (!Hive.isAdapterRegistered(7)) Hive.registerAdapter(UserAdapter());           // ID 7
      
      debugPrint("Adapters registered successfully.");

      // 4. Safely Open Boxes
      await Hive.openBox<Quest>('quests');
      await Hive.openBox<Ritual>('rituals');
      await Hive.openBox<VitalityData>('vitality');
      await Hive.openBox<LogEntry>('logs');
      await Hive.openBox<User>('users');
      await Hive.openBox('settings');
      
      debugPrint("All Hive boxes are open.");
      
      // 5. Initialize Notifications
      final notify = NotificationService();
      await notify.init();

      // Schedule nightly reminder about pending quests/rituals
      final pendingQuests = Hive.box<Quest>('quests').values
          .where((quest) => !quest.isCompleted)
          .length;
      final totalRituals = Hive.box<Ritual>('rituals').length;
      await notify.scheduleNightlyReminder(
        pendingQuestCount: pendingQuests,
        pendingRitualCount: totalRituals, // All rituals reset daily
      );

      // Schedule morning briefing with yesterday's incomplete quest count
      final now = DateTime.now();
      final yesterdayStart = DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 1));
      final yesterdayEnd = yesterdayStart.add(const Duration(days: 1));
      final yesterdayIncomplete = Hive.box<Quest>('quests').values
          .where((q) =>
              !q.isCompleted &&
              q.createdAt.isAfter(yesterdayStart) &&
              q.createdAt.isBefore(yesterdayEnd))
          .length;
      await notify.scheduleMorningBriefing(
        yesterdayIncompleteQuests: yesterdayIncomplete,
      );

      if (mounted) {
        setState(() => _initialized = true);
      }
    } catch (e, stack) {
      debugPrint("FATAL ERROR DURING INIT: $e");
      debugPrint(stack.toString());
      if (mounted) {
        setState(() => _error = e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFF13111C),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'Initialization Failed:\n$_error',
                style: const TextStyle(color: Colors.redAccent),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    if (!_initialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFF13111C),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 64,
                  color: Color(0xFF8B5CF6),
                ),
                const SizedBox(height: 24),
                const CircularProgressIndicator(color: Color(0xFF8B5CF6)),
                const SizedBox(height: 16),
                Text(
                  'SYNCING AURA FORCE...',
                  style: GoogleFonts.orbitron(
                    color: const Color(0xFF8B5CF6),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const AuraScanApp();
  }
}

class AuraScanApp extends StatelessWidget {
  const AuraScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, LogProvider>(
          create: (_) => LogProvider(),
          update: (_, auth, logP) => logP!..updateUserId(auth.currentUser?.username),
        ),
        ChangeNotifierProxyProvider<AuthProvider, RitualProvider>(
          create: (_) => RitualProvider(),
          update: (_, auth, ritualP) => ritualP!..updateUserId(auth.currentUser?.username),
        ),
        ChangeNotifierProxyProvider2<AuthProvider, LogProvider, QuestProvider>(
          create: (_) => QuestProvider(),
          update: (_, auth, logP, questP) => questP!
            ..updateUserId(auth.currentUser?.username)
            ..syncWithLog(logP.totalXPGained),
        ),
        ChangeNotifierProxyProvider4<AuthProvider, LogProvider, QuestProvider, RitualProvider, VitalityProvider>(
          create: (_) => VitalityProvider(),
          update: (_, auth, logP, questP, ritualP, vitalityP) {
            final daysTracked = logP.entries.isEmpty 
              ? 0 
              : DateTime.now().difference(logP.entries.last.timestamp).inDays + 1;
              
            return vitalityP!
              ..updateUserId(auth.currentUser?.username)
              ..syncWithProviders(
                questCompletionRate: questP.completionRate,
                ritualWeeklyConsistency: ritualP.weeklyConsistency,
                ritualMonthlyConsistency: ritualP.monthlyConsistency,
                questStreak: questP.currentQuestStreak,
                ritualBestStreak: ritualP.bestStreak,
                totalDaysTracked: daysTracked,
              );
          },
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          final isDark = themeProvider.isDarkMode;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
              statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
              systemNavigationBarColor: isDark ? const Color(0xFF161427) : Colors.white,
              systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
            ),
            child: MaterialApp(
              title: 'AuraScan',
              debugShowCheckedModeBanner: false,
              themeAnimationDuration: Duration.zero,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
              home: Consumer<AuthProvider>(
                builder: (context, auth, _) {
                  return auth.isAuthenticated ? const HomeScreen() : const LoginScreen();
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
