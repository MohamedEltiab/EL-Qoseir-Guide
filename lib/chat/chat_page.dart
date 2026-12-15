import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import 'admin_chat_list_view.dart';
import 'user_chat_view.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (ChatService.isAdmin) {
      return const AdminChatListView();
    }
    return const UserChatView();
  }
}
