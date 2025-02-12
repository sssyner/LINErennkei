import 'package:cloud_firestore/cloud_firestore.dart';

class Shop {
  final String id;
  final String name;
  final String ownerUid;
  final String lineChannelSecret;
  final String lineAccessToken;
  final int pointsPerVisit;

  Shop({
    required this.id,
    required this.name,
    required this.ownerUid,
    required this.lineChannelSecret,
    required this.lineAccessToken,
    this.pointsPerVisit = 1,
  });

  factory Shop.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Shop(
      id: doc.id,
      name: data['name'] ?? '',
      ownerUid: data['ownerUid'] ?? '',
      lineChannelSecret: data['lineChannelSecret'] ?? '',
      lineAccessToken: data['lineAccessToken'] ?? '',
      pointsPerVisit: data['pointsPerVisit'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'ownerUid': ownerUid,
    'lineChannelSecret': lineChannelSecret,
    'lineAccessToken': lineAccessToken,
    'pointsPerVisit': pointsPerVisit,
  };
}
