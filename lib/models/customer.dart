import 'package:cloud_firestore/cloud_firestore.dart';

class Customer {
  final String id; // LINE userId
  final String displayName;
  final String pictureUrl;
  final int points;
  final int totalVisits;
  final DateTime? lastVisitAt;
  final int totalDonation;
  final DateTime createdAt;

  Customer({
    required this.id,
    required this.displayName,
    this.pictureUrl = '',
    this.points = 0,
    this.totalVisits = 0,
    this.lastVisitAt,
    this.totalDonation = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Customer.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Customer(
      id: doc.id,
      displayName: data['displayName'] ?? '',
      pictureUrl: data['pictureUrl'] ?? '',
      points: data['points'] ?? 0,
      totalVisits: data['totalVisits'] ?? 0,
      lastVisitAt: (data['lastVisitAt'] as Timestamp?)?.toDate(),
      totalDonation: data['totalDonation'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'displayName': displayName,
    'pictureUrl': pictureUrl,
    'points': points,
    'totalVisits': totalVisits,
    'lastVisitAt': lastVisitAt != null ? Timestamp.fromDate(lastVisitAt!) : null,
    'totalDonation': totalDonation,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
