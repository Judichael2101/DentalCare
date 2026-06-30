import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String url = 'https://wospvldwttrjznydogch.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Indvc3B2bGR3dHRyanpueWRvZ2NoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODA3NjA4MzgsImV4cCI6MjA5NjMzNjgzOH0.u-jHmDCfekGzdA6P4vPKZz4QPT3b6OBGnfGWIVVFsI0';

  static Future<void> initialiser() async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }
}