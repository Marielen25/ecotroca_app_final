// lib/src/pages/register_page.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

final supabase = Supabase.instance.client;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();
  
  // Controladores de Dados Pessoais
  final nameCtrl = TextEditingController();
  final cpfCtrl = TextEditingController();
  final dobCtrl = TextEditingController(); // Data de Nascimento
  
  // Controladores de Endereço
  final streetAddressCtrl = TextEditingController();
  final neighborhoodCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final stateCtrl = TextEditingController();
  
  // Controladores de Login
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();
  
  // Estado
  bool loading = false;
  String? error;

  // Máscaras
  final cpfMask = MaskTextInputFormatter(
      mask: '###.###.###-##', 
      filter: {"#": RegExp(r'[0-9]')}
  );
  final dobMask = MaskTextInputFormatter(
      mask: '##/##/####', 
      filter: {"#": RegExp(r'[0-9]')}
  );

  @override
  void dispose() {
    nameCtrl.dispose();
    cpfCtrl.dispose();
    dobCtrl.dispose();
    streetAddressCtrl.dispose();
    neighborhoodCtrl.dispose();
    cityCtrl.dispose();
    stateCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    confirmPassCtrl.dispose();
    super.dispose();
  }

  // --- Função Principal de Cadastro ---
  Future<void> _signUp() async {
    if (!formKey.currentState!.validate()) return;
    
    if (passCtrl.text != confirmPassCtrl.text) {
      setState(() => error = 'As senhas não coincidem.');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      // 1) Cadastro por e-mail/senha
      final AuthResponse res = await supabase.auth.signUp(
        email: emailCtrl.text.trim(),
        password: passCtrl.text,
      );

      final userId = res.user?.id;
      if (userId == null) {
        throw 'Falha ao criar usuário. ID nulo.';
      }

      // 2) Processar Data de Nascimento
      String? formattedDob;
      final dobText = dobCtrl.text.trim();
      if (dobText.isNotEmpty) {
        final parts = dobText.split('/');
        if (parts.length == 3) {
           formattedDob = '${parts[2]}-${parts[1]}-${parts[0]}'; // YYYY-MM-DD
        }
      }

      // 3) Criar perfil na tabela profiles
      final insertMap = {
        'id': userId,
        'full_name': nameCtrl.text.trim(),
        'cpf': cpfMask.getUnmaskedText(),
        'street_address': streetAddressCtrl.text.trim(),
        'neighborhood': neighborhoodCtrl.text.trim(),
        'city': cityCtrl.text.trim(),
        'state': stateCtrl.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (formattedDob != null) insertMap['date_of_birth'] = formattedDob;

      await supabase.from('profiles').upsert(insertMap);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Conta criada com sucesso! Verifique seu e-mail para confirmação.'))
        );
        Navigator.pop(context);
      }
      
    } on AuthException catch (e) {
      setState(() => error = 'Erro de Autenticação: ${e.message}');
    } catch (e) {
      setState(() => error = 'Falha inesperada: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: ListView(
                shrinkWrap: true,
                children: [
                  const Text('Dados Pessoais', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nome Completo'),
                    validator: (v) => (v == null || v.isEmpty) ? 'Informe o nome completo' : null,
                  ),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: cpfCtrl,
                    decoration: const InputDecoration(labelText: 'CPF'),
                    keyboardType: TextInputType.number,
                    inputFormatters: [cpfMask],
                    validator: (v) => (v == null || cpfMask.getUnmaskedText().length != 11) ? 'CPF inválido (11 dígitos)' : null,
                  ),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: dobCtrl,
                    decoration: const InputDecoration(labelText: 'Data de Nascimento (DD/MM/AAAA)'),
                    keyboardType: TextInputType.number,
                    inputFormatters: [dobMask],
                    validator: (v) => (v == null || dobMask.getUnmaskedText().length != 8) ? 'Data inválida' : null,
                  ),
                  const SizedBox(height: 32),

                  const Text('Endereço', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: streetAddressCtrl,
                    decoration: const InputDecoration(labelText: 'Rua e Número'),
                    validator: (v) => v?.isEmpty == true ? 'Rua e número obrigatórios' : null,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: neighborhoodCtrl,
                    decoration: const InputDecoration(labelText: 'Bairro'),
                    validator: (v) => v?.isEmpty == true ? 'Bairro obrigatório' : null,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: cityCtrl,
                          decoration: const InputDecoration(labelText: 'Cidade'),
                          validator: (v) => v?.isEmpty == true ? 'Obrigatório' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: stateCtrl,
                          decoration: const InputDecoration(labelText: 'Estado'),
                          validator: (v) => v?.isEmpty == true ? 'Obrigatório' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  const Text('Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) => (v == null || v.isEmpty) ? 'Informe o e-mail' : null,
                  ),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: passCtrl,
                    decoration: const InputDecoration(labelText: 'Senha (Mín. 6 caracteres)'),
                    obscureText: true,
                    validator: (v) => (v == null || v.length < 6) ? 'Mín. 6 caracteres' : null,
                  ),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: confirmPassCtrl,
                    decoration: const InputDecoration(labelText: 'Confirmar Senha'),
                    obscureText: true,
                    validator: (v) {
                      if (v == null || v.length < 6) return 'Mín. 6 caracteres';
                      if (v != passCtrl.text) return 'As senhas não coincidem';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  if (error != null) 
                    Text(error!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  
                  FilledButton(
                    onPressed: loading ? null : _signUp,
                    child: loading 
                        ? const CircularProgressIndicator(color: Colors.white) 
                        : const Text('Criar conta'),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
