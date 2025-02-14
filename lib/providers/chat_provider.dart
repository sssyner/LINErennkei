import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/message.dart';
import '../services/chat_service.dart';
import 'shop_provider.dart';

final chatServiceProvider = Provider((ref) => ChatService());

final latestMessagesProvider = StreamProvider<List<Message>>((ref) {
  final shopId = ref.watch(shopIdProvider);
  if (shopId == null) return Stream.value([]);
  return ref.watch(chatServiceProvider).watchLatestMessages(shopId);
});

final customerMessagesProvider =
    StreamProvider.family<List<Message>, String>((ref, customerId) {
  final shopId = ref.watch(shopIdProvider);
  if (shopId == null) return Stream.value([]);
  return ref
      .watch(chatServiceProvider)
      .watchMessages(shopId, customerId: customerId);
});
