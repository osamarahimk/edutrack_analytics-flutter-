import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supa_constants.dart';
import 'services/auth_service.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/admin_dashboard.dart'; // Imported for easy testing

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Supabase
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  // 2. Run App with Providers (Required for AuthService)
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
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
      title: 'EduTrack Analytics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Using the EduTrack Deep Blue
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue[900]!),
        useMaterial3: true,
      ),
      // 3. Set the home screen
      // TIP: To test Admin Dashboard directly (bypass login), 
      // change 'LoginScreen()' to: 
      // AdminDashboard(schoolName: "Test School", schoolId: "123")
      home: const LoginScreen(),
    );
  }
}