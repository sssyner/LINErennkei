import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String customerId;
  final String direction; // "incoming" | "outgoing"
  final String text;
  final String? imageUrl;
  final DateTime timestamp;

  Message({
    required this.id,
    required this.customerId,
    required this.direction,
    required this.text,
    this.imageUrl,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  bool get isIncoming => direction == 'incoming';

  factory Message.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Message(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      direction: data['direction'] ?? 'incoming',
      text: data['text'] ?? '',
      imageUrl: data['imageUrl'],
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'customerId': customerId,
    'direction': direction,
    'text': text,
    'imageUrl': imageUrl,
    'timestamp': Timestamp.fromDate(timestamp),
  };
}
