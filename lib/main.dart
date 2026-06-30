// lib/main.dart
import 'package:flutter/material.dart';
import 'config/supabase_config.dart';
import 'screens/auth/login_screen.dart';
import 'screens/patient/home_patient_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialiser();
  runApp(const DentalCareApp());
}

class DentalCareApp extends StatelessWidget {
  const DentalCareApp({super.key});

@override
Widget build(BuildContext context) {
  return MaterialApp( // N'oubliez pas le "return" ici !
    title: 'Dental Care',
    initialRoute: '/',
    routes: {
      '/': (context) => const LoginScreen(), 
      '/login': (context) => const LoginScreen(),
      '/home_patient': (context) => const HomePatientScreen(),
      // Ajoutez ici toutes vos autres routes
    },
    // Si vous n'utilisez pas la table 'routes', 
    // utilisez onGenerateRoute ou home.
  );
}
}