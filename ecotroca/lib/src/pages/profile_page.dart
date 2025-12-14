// lib/src/pages/profile_page.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

final supabase = Supabase.instance.client;

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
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
  
  // Estado
  bool _loading = true;
  bool _isSaving = false;
  String? _error;

  // Máscaras
  final cpfMask = MaskTextInputFormatter(mask: '###.###.###-##', filter: {"#": RegExp(r'[0-9]')});
  final dobMask = MaskTextInputFormatter(mask: '##/##/####', filter: {"#": RegExp(r'[0-9]')});

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    cpfCtrl.dispose();
    dobCtrl.dispose();
    streetAddressCtrl.dispose();
    neighborhoodCtrl.dispose();
    cityCtrl.dispose();
    stateCtrl.dispose();
    super.dispose();
  }

  // --- Funções de Carregamento de Dados ---
  Future<void> _fetchProfileData() async {
    final userId = supabase.auth.currentUser!.id;
    setState(() => _loading = true);
    
    try {
      final data = await supabase
          .from('profiles')
          .select() 
          .eq('id', userId)
          .maybeSingle();

      if (data == null) return;
      
      // Formata a data de nascimento (YYYY-MM-DD -> DD/MM/AAAA)
      String? formattedDob;
      if (data['date_of_birth'] != null) {
        final date = DateTime.parse(data['date_of_birth'] as String);
        formattedDob = dobMask.maskText(
          '${date.day.toString().padLeft(2, '0')}${date.month.toString().padLeft(2, '0')}${date.year}'
        );
      }

      // Preenche os controladores
      nameCtrl.text = data['full_name'] ?? '';
      cpfCtrl.text = cpfMask.maskText(data['cpf'] ?? '');
      dobCtrl.text = formattedDob ?? '';
      streetAddressCtrl.text = data['street_address'] ?? '';
      neighborhoodCtrl.text = data['neighborhood'] ?? '';
      cityCtrl.text = data['city'] ?? '';
      stateCtrl.text = data['state'] ?? '';

    } catch (e) {
      debugPrint('Erro ao carregar perfil: $e');
      if(mounted) setState(() => _error = 'Falha ao carregar dados do perfil.');
    } finally {
      if(mounted) setState(() => _loading = false);
    }
  }
  
  // --- Função Principal de Atualização ---
  Future<void> _updateProfile() async {
    if (!formKey.currentState!.validate()) return;
    
    setState(() {
      _isSaving = true;
      _error = null;
    });
    
    final userId = supabase.auth.currentUser!.id;

    try {
      // Formatar Data de Nascimento (DD/MM/AAAA -> YYYY-MM-DD)
      String? formattedDob;
      final dobText = dobCtrl.text.trim();
      if (dobText.isNotEmpty) {
        final parts = dobText.split('/');
        if (parts.length == 3) {
           formattedDob = '${parts[2]}-${parts[1]}-${parts[0]}'; // YYYY-MM-DD
        }
      }

      // Criar mapa para atualização
      final updateMap = {
        'id': userId,
        'full_name': nameCtrl.text.trim(),
        'cpf': cpfMask.getUnmaskedText(),
        'street_address': streetAddressCtrl.text.trim(),
        'neighborhood': neighborhoodCtrl.text.trim(),
        'city': cityCtrl.text.trim(),
        'state': stateCtrl.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (formattedDob != null) updateMap['date_of_birth'] = formattedDob;

      await supabase.from('profiles').upsert(updateMap);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil atualizado com sucesso!'))
        );
      }
      
    } catch (e) {
      if(mounted) setState(() => _error = 'Falha ao salvar: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // --- Widget Build ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meu Perfil')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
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

                        if (_error != null) 
                          Text(_error!, style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 16),
                        
                        FilledButton(
                          onPressed: _isSaving ? null : _updateProfile,
                          child: _isSaving 
                              ? const CircularProgressIndicator(color: Colors.white) 
                              : const Text('Salvar Alterações'),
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
