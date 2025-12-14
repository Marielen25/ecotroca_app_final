// lib/src/pages/materials_list_page.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'material_detail_page.dart'; // <-- nova tela de detalhes

final supabase = Supabase.instance.client;

class MaterialsListPage extends StatefulWidget {
  const MaterialsListPage({super.key});

  @override
  State<MaterialsListPage> createState() => _MaterialsListPageState();
}

class _MaterialsListPageState extends State<MaterialsListPage> {
  bool _loading = true;
  String? _error;
  List<dynamic> _materials = [];
  String? _selectedCategory;

  final categories = ['Todos', 'Plástico', 'Metal', 'Papel', 'Vidro', 'Outro'];

  @override
  void initState() {
    super.initState();
    _fetchMaterials();
  }

  Future<void> _fetchMaterials() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      dynamic query;

      if (_selectedCategory != null && _selectedCategory != 'Todos') {
        query = supabase
            .from('materials')
            .select()
            .eq('category', _selectedCategory!)
            .order('created_at', ascending: false);
      } else {
        query = supabase
            .from('materials')
            .select()
            .order('created_at', ascending: false);
      }

      final data = await query;

      setState(() {
        _materials = data;
      });
    } catch (e) {
      setState(() => _error = 'Erro ao carregar materiais: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Materiais Publicados')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButtonFormField<String>(
              value: _selectedCategory ?? 'Todos',
              items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) {
                setState(() => _selectedCategory = v);
                _fetchMaterials();
              },
              decoration: const InputDecoration(labelText: 'Filtrar por categoria'),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _materials.length,
                        itemBuilder: (context, index) {
                          final material = _materials[index];
                          final images = (material['image_urls'] as List?) ?? [];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(material['title'] ?? '',
                                      style: Theme.of(context).textTheme.titleLarge),
                                  const SizedBox(height: 8),
                                  Text(material['description'] ?? ''),
                                  const SizedBox(height: 8),
                                  Text('Categoria: ${material['category'] ?? '-'}'),
                                  Text('Quantidade: ${material['quantity'] ?? '-'}'),
                                  Text('Condição: ${material['condition'] ?? '-'}'),
                                  Text('Localização: ${material['location'] ?? '-'}'),
                                  const SizedBox(height: 8),
                                  if (images.isNotEmpty)
                                    SizedBox(
                                      height: 100,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: images.length,
                                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                                        itemBuilder: (context, i) {
                                          return Image.network(images[i],
                                              width: 100, fit: BoxFit.cover);
                                        },
                                      ),
                                    ),
                                  const SizedBox(height: 12),

                                  // --- Botão Solicitar Material ---
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              MaterialDetailPage(material: material),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.shopping_cart),
                                    label: const Text('Solicitar Material'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
