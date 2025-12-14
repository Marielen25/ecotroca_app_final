// lib/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // Escuta as mudanças no estado de autenticação do Supabase
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Mostra um indicador de progresso enquanto a conexão é estabelecida
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final session = snapshot.data?.session;

        // Se houver uma sessão ativa, o usuário está logado
        if (session != null) {
          return const HomePage();
        } else {
          // Se não houver sessão, redireciona para a tela de login
          return const LoginPage();
        }
      },
    );
  }
}
