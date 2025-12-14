// lib/src/app.dart

import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/chat_page.dart';
import 'pages/conversations_page.dart';
import 'pages/material_detail_page.dart';
import 'pages/materials_list_page.dart';   // ✅ nome correto
import 'pages/material_form_page.dart';   // ✅ nome correto
import 'pages/profile_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/reset_password_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoTroca',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/perfil': (context) => const ProfilePage(),
        '/adicionar': (context) => const MaterialFormPage(),   // ✅ corrigido
        '/materiais': (context) => const MaterialsListPage(),  // ✅ corrigido
        '/conversas': (context) => const ConversationsPage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/reset': (context) => const ResetPasswordPage(),
      },
    );
  }
}
