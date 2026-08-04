import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/main_screen.dart';
import 'screens/chapter_screen.dart';
import 'screens/milestone_screen.dart';
import 'screens/meetings_screen.dart';
import 'firebase_options.dart';
import 'services/firebase_service.dart';
import 'services/notification_service.dart';
import 'widgets/app_banner.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Background FCM handler only works on mobile, not web
  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Run in the background so it never blocks startup/rendering.
  // Fire-and-forget: errors are caught inside seedDatabase().
  unawaited(FirebaseService().seedDatabase());
  if (!kIsWeb) {
    await NotificationService().init();
  }


  NotificationService().onNotificationTap = (payload) {
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    if (payload == 'meetings') {
      nav.push(MaterialPageRoute(builder: (_) => const MeetingsScreen()));
    } else if (payload != null && payload.startsWith('chapter:')) {
      final num = int.tryParse(payload.substring('chapter:'.length)) ?? 1;
      nav.push(MaterialPageRoute(builder: (_) => ChapterScreen(chapterNum: num)));
    }
  };

  NotificationService().onInAppBanner = (title, body, {route}) {
    final overlay = appNavigatorKey.currentState?.overlay;
    if (overlay == null) return;
    IconData icon = Icons.notifications_active_outlined;
    if (route == 'meetings') icon = Icons.event_outlined;
    if (route != null && route.startsWith('chapter:')) icon = Icons.menu_book_outlined;
    showAppBanner(overlay, title, body, route: route, icon: icon);
  };

  final prefs = await SharedPreferences.getInstance();
  final bool hasSeenOnboarding = prefs.getBool('seen_onboarding') ?? false;
  final bool isLoggedIn = FirebaseAuth.instance.currentUser != null;

  String initialRoute = '/onboarding';
  if (hasSeenOnboarding) {
    initialRoute = isLoggedIn ? '/main' : '/auth';
  }

  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reading Club',
      debugShowCheckedModeBanner: false,
      navigatorKey: appNavigatorKey,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A1A14),
        textTheme: GoogleFonts.outfitTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
      ),
      initialRoute: initialRoute,
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/auth': (context) => const AuthScreen(),
        '/main': (context) => const MainScreen(),
        '/chapter': (context) => const ChapterScreen(),
        '/milestone': (context) => const MilestoneScreen(),
        '/meetings': (context) => const MeetingsScreen(),
      },
    );
  }
}
