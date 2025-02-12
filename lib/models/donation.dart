import 'package:cloud_firestore/cloud_firestore.dart';

class Donation {
  final String id;
  final String customerId;
  final String customerName;
  final int amount;
  final String? stripeSessionId;
  final DateTime timestamp;

  Donation({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.amount,
    this.stripeSessionId,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory Donation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Donation(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? '',
      amount: data['amount'] ?? 0,
      stripeSessionId: data['stripeSessionId'],
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'customerId': customerId,
    'customerName': customerName,
    'amount': amount,
    'stripeSessionId': stripeSessionId,
    'timestamp': Timestamp.fromDate(timestamp),
  };
}
