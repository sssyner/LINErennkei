import 'package:cloud_firestore/cloud_firestore.dart';

class Visit {
  final String id;
  final String customerId;
  final String customerName;
  final int pointsEarned;
  final DateTime timestamp;

  Visit({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.pointsEarned,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory Visit.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Visit(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? '',
      pointsEarned: data['pointsEarned'] ?? 0,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'customerId': customerId,
    'customerName': customerName,
    'pointsEarned': pointsEarned,
    'timestamp': Timestamp.fromDate(timestamp),
  };
}
