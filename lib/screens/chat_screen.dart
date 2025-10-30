// lib/screens/chat_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../models/chat_message.dart';
import 'package:flutter_markdown/flutter_markdown.dart'; // <--- IMPORT BARU

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final textController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asisten Islami Pintar (Gemini)'),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: <Widget>[
          // List Pesan
          Expanded(
            child: ListView.builder(
              reverse: true, // Untuk menampilkan pesan terbaru di bawah
              itemCount: chatProvider.messages.length,
              itemBuilder: (context, index) {
                final message = chatProvider.messages.reversed.toList()[index];
                return MessageBubble(message: message);
              },
            ),
          ),

          // Input Pesan
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: textController,
                    decoration: InputDecoration(
                      hintText: 'Tanyakan tentang Islam...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                chatProvider.isSending
                    ? const CircularProgressIndicator()
                    : IconButton(
                        icon: const Icon(Icons.send, color: Colors.teal),
                        onPressed: () {
                          chatProvider.sendMessage(textController.text);
                          textController.clear();
                        },
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser ? Colors.teal.shade100 : Colors.grey.shade200,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15),
            topRight: Radius.circular(15),
            bottomLeft: isUser ? Radius.circular(15) : Radius.circular(5),
            bottomRight: isUser ? Radius.circular(5) : Radius.circular(15),
          ),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),

        // --- REVISI DI SINI ---
        // Kita ganti 'Text' dengan 'MarkdownBody'
        child: MarkdownBody(
          data: message.text,
          selectable: true, // Agar teks bisa di-copy
          styleSheet: MarkdownStyleSheet(
            // 'p' adalah style untuk paragraf (teks biasa)
            p: TextStyle(color: isUser ? Colors.teal.shade900 : Colors.black87),
            // Anda juga bisa mengatur style 'strong' (bold) jika mau
            strong: TextStyle(
              color: isUser ? Colors.teal.shade900 : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        // --- BATAS REVISI ---
      ),
    );
  }
}
