// lib/src/pages/material_form_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class MaterialFormPage extends StatefulWidget {
  const MaterialFormPage({super.key});

  @override
  State<MaterialFormPage> createState() => _MaterialFormPageState();
}

class _MaterialFormPageState extends State<MaterialFormPage> {
  final formKey = GlobalKey<FormState>();

  // Controladores
  final titleCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  final quantityCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final stateCtrl = TextEditingController();

  String? selectedCategory;
  String? selectedCondition;
  List<XFile> selectedImages = [];

  bool _loading = false;
  String? _error;

  final categories = ['Plástico', 'Metal', 'Papel', 'Vidro', 'Outro'];
  final conditions = ['Novo', 'Usado', 'Reciclável'];

  // Selecionar imagens
  Future<void> pickImages() async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 75);
    if (files != null && files.length <= 3) {
      setState(() => selectedImages = files);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione até 3 imagens.'))
      );
    }
  }

  // Upload das imagens para Supabase Storage
  Future<List<String>> uploadImages(String userId, List<XFile> files) async {
    final urls = <String>[];

    for (final file in files) {
      final ext = file.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
      final path = '$userId/$fileName';

      await supabase.storage.from('material-images').upload(
        path,
        File(file.path),
        fileOptions: const FileOptions(upsert: true),
      );

      final url = supabase.storage.from('material-images').getPublicUrl(path);
      urls.add(url);
    }

    return urls;
  }

  // Inserir material no Supabase
  Future<void> submitMaterial() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final userId = supabase.auth.currentUser!.id;
      final imageUrls = await uploadImages(userId, selectedImages);

      final material = {
        'user_id': userId,
        'title': titleCtrl.text.trim(),
        'description': descriptionCtrl.text.trim(),
        'category': selectedCategory,
        'quantity': int.parse(quantityCtrl.text.trim()),
        'condition': selectedCondition,
        'location': locationCtrl.text.trim(),
        'city': cityCtrl.text.trim(),
        'state': stateCtrl.text.trim(),
        'image_urls': imageUrls,
        'created_at': DateTime.now().toIso8601String(),
      };

      await supabase.from('materials').insert(material);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Material publicado com sucesso!'))
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Erro ao salvar: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publicar Novo Material')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Título / Nome'),
                validator: (v) => v == null || v.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descriptionCtrl,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 3,
                validator: (v) => v == null || v.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => selectedCategory = v),
                decoration: const InputDecoration(labelText: 'Categoria'),
                validator: (v) => v == null ? 'Selecione uma categoria' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: quantityCtrl,
                decoration: const InputDecoration(labelText: 'Quantidade'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedCondition,
                items: conditions.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => selectedCondition = v),
                decoration: const InputDecoration(labelText: 'Condição'),
                validator: (v) => v == null ? 'Selecione a condição' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: locationCtrl,
                decoration: const InputDecoration(labelText: 'Localização (Cidade / Estado)'),
                validator: (v) => v == null || v.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: cityCtrl,
                decoration: const InputDecoration(labelText: 'Cidade'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: stateCtrl,
                decoration: const InputDecoration(labelText: 'Estado'),
              ),
              const SizedBox(height: 12),
              Text('Imagens (máximo 3 arquivos)', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: selectedImages.map((img) => Image.file(File(img.path), width: 80)).toList(),
              ),
              TextButton.icon(
                onPressed: pickImages,
                icon: const Icon(Icons.photo_library),
                label: const Text('Escolher Arquivos'),
              ),
              const SizedBox(height: 24),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _loading ? null : submitMaterial,
                child: _loading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('Publicar Material'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
