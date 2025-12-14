// lib/main.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'src/app.dart';

// Variável global para acesso fácil ao Supabase em qualquer lugar
final supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // --- ⚠️ Substitua pelas suas chaves reais ⚠️ ---
  await Supabase.initialize(
    url: 'https://tiqvpwecgmldxiivrmuh.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRpcXZwd2VjZ21sZHhpaXZybXVoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU0ODI4OTksImV4cCI6MjA4MTA1ODg5OX0.1PBjqepRoCkjDu1o4csxiYlsArQYEhm9OoFd5-gphQQ',
  );
  // ----------------------------------------------------

  runApp(const MyApp());
}
