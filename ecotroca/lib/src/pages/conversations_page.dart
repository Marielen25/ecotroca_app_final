// lib/src/pages/conversations_page.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'chat_page.dart';

final supabase = Supabase.instance.client;

class ConversationsPage extends StatefulWidget {
  const ConversationsPage({super.key});

  @override
  State<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends State<ConversationsPage> {
  List<dynamic> _conversations = [];

  @override
  void initState() {
    super.initState();
    _fetchConversations();
  }

  Future<void> _fetchConversations() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    // Busca todas as mensagens onde o usuário é remetente ou destinatário
    final data = await supabase
        .from('messages')
        .select('material_id, sender_id, receiver_id, content, created_at, materials(title), profiles!messages_sender_id_fkey(full_name)')
        .or('sender_id.eq.${user.id},receiver_id.eq.${user.id}')
        .order('created_at', ascending: false);

    // Agrupa por material_id (última mensagem de cada conversa)
    final Map<String, dynamic> lastMessages = {};
    for (var msg in data) {
      lastMessages[msg['material_id']] = msg;
    }

    setState(() {
      _conversations = lastMessages.values.toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userId = supabase.auth.currentUser?.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Conversas')),
      body: ListView.builder(
        itemCount: _conversations.length,
        itemBuilder: (context, index) {
          final conv = _conversations[index];
          final materialTitle = conv['materials']?['title'] ?? 'Material';
          final lastMessage = conv['content'] ?? '';
          final isMine = conv['sender_id'] == userId;
          final donorName = conv['profiles']?['full_name'] ?? 'Usuário';

          return ListTile(
            title: Text(materialTitle),
            subtitle: Text(
              '${isMine ? "Você: " : "$donorName: "} $lastMessage',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chat),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatPage(
                    materialId: conv['material_id'],
                    receiverId: conv['sender_id'] == userId
                        ? conv['receiver_id']
                        : conv['sender_id'],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
