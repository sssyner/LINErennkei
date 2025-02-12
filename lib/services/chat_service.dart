import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../models/message.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  CollectionReference _messagesRef(String shopId) =>
      _db.collection('shops').doc(shopId).collection('messages');

  Stream<List<Message>> watchMessages(String shopId, {String? customerId}) {
    Query query = _messagesRef(shopId).orderBy('timestamp', descending: true);
    if (customerId != null) {
      query = query.where('customerId', isEqualTo: customerId);
    }
    return query.limit(100).snapshots().map(
        (snap) => snap.docs.map((d) => Message.fromFirestore(d)).toList());
  }

  /// Get the latest message per customer for chat list
  Stream<List<Message>> watchLatestMessages(String shopId) {
    return _messagesRef(shopId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) {
      final messages = snap.docs.map((d) => Message.fromFirestore(d)).toList();
      final latestByCustomer = <String, Message>{};
      for (final msg in messages) {
        if (!latestByCustomer.containsKey(msg.customerId)) {
          latestByCustomer[msg.customerId] = msg;
        }
      }
      return latestByCustomer.values.toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    });
  }

  /// Send a reply to a customer via Cloud Functions → LINE Push API
  Future<void> sendMessage(String shopId, String customerId, String text) async {
    // Save to Firestore
    await _messagesRef(shopId).add(Message(
      id: '',
      customerId: customerId,
      direction: 'outgoing',
      text: text,
    ).toMap());

    // Call Cloud Function to send via LINE
    try {
      await _functions.httpsCallable('sendLineMessage').call({
        'shopId': shopId,
        'customerId': customerId,
        'text': text,
      });
    } catch (e) {
      // In mock mode, the function may not be deployed yet
      // Message is already saved to Firestore
    }
  }

  /// Broadcast message to all customers
  Future<void> broadcastMessage(String shopId, String text) async {
    try {
      await _functions.httpsCallable('broadcastMessage').call({
        'shopId': shopId,
        'text': text,
      });
    } catch (e) {
      // In mock mode, save broadcast to Firestore manually
      final customersSnap = await _db
          .collection('shops')
          .doc(shopId)
          .collection('customers')
          .get();
      final batch = _db.batch();
      for (final doc in customersSnap.docs) {
        final msgRef = _messagesRef(shopId).doc();
        batch.set(msgRef, Message(
          id: '',
          customerId: doc.id,
          direction: 'outgoing',
          text: text,
        ).toMap());
      }
      await batch.commit();
    }
  }
}
