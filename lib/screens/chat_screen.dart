import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChatProvider>();

    WidgetsBinding.instance
        .addPostFrameCallback((_) => scrollToBottom());

    return Scaffold(
      appBar: AppBar(title: const Text("Learning Chat")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: provider.messages.length,
              itemBuilder: (_, i) =>
                  ChatBubble(message: provider.messages[i]),
            ),
          ),

          if (provider.isLoading) const TypingIndicator(),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: !provider.isLoading,
                  decoration: const InputDecoration(
                    hintText: "Enter answer...",
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: provider.isLoading
                    ? null
                    : () {
                        if (controller.text.isEmpty) return;
                        provider.sendAnswer(controller.text);
                        controller.clear();
                      },
              )
            ],
          )
        ],
      ),
    );
  }
}