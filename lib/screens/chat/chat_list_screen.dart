import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/chat_provider.dart';
import '../../providers/customer_provider.dart';
import '../broadcast/broadcast_screen.dart';
import 'chat_screen.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latestMessages = ref.watch(latestMessagesProvider);
    final customers = ref.watch(customersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('チャット'),
        actions: [
          IconButton(
            icon: const Icon(Icons.campaign),
            tooltip: '一斉配信',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BroadcastScreen()),
            ),
          ),
        ],
      ),
      body: latestMessages.when(
        data: (messages) {
          if (messages.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('まだメッセージがありません', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  SizedBox(height: 8),
                  Text('LINEで友だち追加されると\nここにチャットが表示されます', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          final customerList = customers.value ?? [];
          final customerMap = {for (final c in customerList) c.id: c};

          return ListView.builder(
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              final customer = customerMap[msg.customerId];
              final name = customer?.displayName ?? msg.customerId;
              final pic = customer?.pictureUrl ?? '';

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: pic.isNotEmpty ? CachedNetworkImageProvider(pic) : null,
                  child: pic.isEmpty ? Text(name.isNotEmpty ? name[0] : '?') : null,
                ),
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                  msg.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  _formatTime(msg.timestamp),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      customerId: msg.customerId,
                      customerName: name,
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('エラー: $e')),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return DateFormat('HH:mm').format(dt);
    }
    return DateFormat('M/d').format(dt);
  }
}
