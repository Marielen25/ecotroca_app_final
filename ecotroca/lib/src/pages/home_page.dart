import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _userName = 'Usuário';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    final profile = await supabase
        .from('profiles')
        .select('full_name')
        .eq('id', userId)
        .single();

    setState(() {
      _userName = profile['full_name'] ?? 'Usuário';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          'assets/images/ecotroca_logo.png',
          height: 32,
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.green),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'Olá, $_userName!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Meu Perfil'),
              onTap: () {
                Navigator.pushNamed(context, '/perfil');
              },
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Adicionar Material'),
              onTap: () {
                Navigator.pushNamed(context, '/adicionar');
              },
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Ver Materiais'),
              onTap: () {
                Navigator.pushNamed(context, '/materiais');
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Chat'),
              onTap: () {
                Navigator.pushNamed(context, '/conversas');
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.asset(
              'assets/images/banner_inicio.png',
              fit: BoxFit.cover,
              width: double.infinity,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.add_circle_outline,
                          color: Colors.white),
                      label: const Text('Começar Agora',
                          style: TextStyle(color: Colors.white)),
                      onPressed: () {
                        Navigator.pushNamed(context, '/adicionar');
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.search, color: Colors.white),
                      label: const Text('Ver Materiais',
                          style: TextStyle(color: Colors.white)),
                      onPressed: () {
                        Navigator.pushNamed(context, '/materiais');
                      },
                    ),
                  ),
                ],
              ),
            ),
           FutureBuilder<List<Map<String, dynamic>>>(
  future: supabase
      .from('materiais')
      .select('title, description, image_urls')
      .order('created_at', ascending: false)
      .limit(5),
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    final materiais = snapshot.data!;
    if (materiais.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Nenhum material adicionado ainda.'),
      );
    }

    return CarouselSlider(
      options: CarouselOptions(
        height: 200,
        enlargeCenterPage: true,
        viewportFraction: 0.8,
        enableInfiniteScroll: false,
      ),
      items: materiais.map((material) {
        final imageList = material['image_urls'] as List<dynamic>? ?? [];
        final imageUrl = imageList.isNotEmpty ? imageList.first : null;

        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (imageUrl != null)
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: Image.network(
                    imageUrl,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material['title'] ?? 'Sem título',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      material['description'] ?? 'Sem descrição',
                      style: const TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  },
),const SizedBox(height: 16)
            ,
            _buildStepCard(Icons.recycling, 'Doe Materiais',
                'Publique materiais recicláveis limpos e em boas condições.'),
            _buildStepCard(Icons.connect_without_contact, 'Conecte-se',
                'Conecte-se com catadores, artesãos e professores.'),
            _buildStepCard(Icons.eco, 'Gere Impacto',
                'Acompanhe o impacto positivo no meio ambiente e na sociedade.'),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialCard(String title, String description) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(description,
                style: const TextStyle(fontSize: 14, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Icon(icon, color: Colors.green, size: 32),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          subtitle: Text(description,
              style: const TextStyle(fontSize: 14, color: Colors.black87)),
        ),
      ),
    );
  }
}
