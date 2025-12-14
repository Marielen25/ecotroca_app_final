// lib/src/pages/chat_page.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class ChatPage extends StatefulWidget {
  final String materialId;
  final String receiverId;

  const ChatPage({super.key, required this.materialId, required this.receiverId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  List<dynamic> _messages = [];

  @override
  void initState() {
    super.initState();
    _fetchMessages();

    // Escuta em tempo real novas mensagens usando a API atualizada
    supabase
        .channel('messages_channel')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            _fetchMessages();
          },
        )
        .subscribe();
  }

  Future<void> _fetchMessages() async {
    final data = await supabase
        .from('messages')
        .select()
        .eq('material_id', widget.materialId)
        .order('created_at', ascending: true);

    setState(() {
      _messages = data;
    });
  }

  Future<void> _sendMessage() async {
    final user = supabase.auth.currentUser;
    if (user == null || _controller.text.trim().isEmpty) return;

    await supabase.from('messages').insert({
      'material_id': widget.materialId,
      'sender_id': user.id,
      'receiver_id': widget.receiverId,
      'content': _controller.text.trim(),
    });

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final userId = supabase.auth.currentUser?.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMine = msg['sender_id'] == userId;

                return Align(
                  alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMine ? Colors.green[200] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(msg['content']),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Digite sua mensagem...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
