// lib/src/pages/material_detail_page.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class MaterialDetailPage extends StatelessWidget {
  final Map<String, dynamic> material;

  const MaterialDetailPage({super.key, required this.material});

  @override
  Widget build(BuildContext context) {
    final currentUserId = supabase.auth.currentUser!.id;
    final donorId = material['user_id']; // precisa estar salvo na tabela materials
    final isOwner = currentUserId == donorId;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do Material')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(
              material['title'] ?? '',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(material['description'] ?? ''),
            const SizedBox(height: 8),
            Text('Categoria: ${material['category'] ?? '-'}'),
            Text('Quantidade: ${material['quantity'] ?? '-'}'),
            Text('Condição: ${material['condition'] ?? '-'}'),
            Text('Localização: ${material['location'] ?? '-'}'),
            const SizedBox(height: 16),

            // Exibir imagens
            if (material['image_urls'] != null &&
                (material['image_urls'] as List).isNotEmpty)
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: (material['image_urls'] as List).length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final url = (material['image_urls'] as List)[i];
                    return Image.network(url, width: 120, fit: BoxFit.cover);
                  },
                ),
              ),

            const SizedBox(height: 24),

            // Se for o dono do material
            if (isOwner)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Você é o doador desse produto',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('Perfil: ${material['donor_name'] ?? 'Você'}'),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Doador: ${material['donor_name'] ?? 'Desconhecido'}'),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      // Aqui você pode abrir uma tela de chat ou mandar mensagem
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Função de mensagem ainda não implementada'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.message),
                    label: const Text('Solicitar Material'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
