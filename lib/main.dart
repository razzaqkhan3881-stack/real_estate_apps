import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:real_estate_apps/core/providers/user_profile_provider.dart';
import 'package:real_estate_apps/features/auth/presentation/screens/home_hub_screens/splash_screen.dart';
import 'package:real_estate_apps/features/properties/presentation/screens/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://kfmjlyemxaolqlntgzvl.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtmbWpseWVteGFvbHFsbnRnenZsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzEyMjUxMDksImV4cCI6MjA4NjgwMTEwOX0.y8SNKcYVcAM-hz1QffqvritS6mfejBXKkl40TtA-CT8',
  );

  runApp(const HomeHubApp());
}

class HomeHubApp extends StatelessWidget {
  const HomeHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProfileProvider()),

        // ChangeNotifierProvider(create: (_) => BookingProvider()),
        // ChangeNotifierProvider(create: (_) => NotificationsProvider()),
      ],
      child: MaterialApp(
        title: 'HomeHub',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
          useMaterial3: true,
          fontFamily: 'Inter',
        ),
        home: session != null
            ? UserDashBoardScreen(userId: session.user.id)
            : const SplashScreen(),
      ),
    );
  }
}
