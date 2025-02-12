import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/shop.dart';

class ShopService {
  final _db = FirebaseFirestore.instance;

  CollectionReference get _shopsRef => _db.collection('shops');

  Future<Shop?> getShopByOwner(String ownerUid) async {
    final snap = await _shopsRef
        .where('ownerUid', isEqualTo: ownerUid)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return Shop.fromFirestore(snap.docs.first);
  }

  Future<Shop> createShop(Shop shop) async {
    final doc = await _shopsRef.add(shop.toMap());
    return Shop(
      id: doc.id,
      name: shop.name,
      ownerUid: shop.ownerUid,
      lineChannelSecret: shop.lineChannelSecret,
      lineAccessToken: shop.lineAccessToken,
      pointsPerVisit: shop.pointsPerVisit,
    );
  }

  Future<void> updateShop(String shopId, Map<String, dynamic> data) {
    return _shopsRef.doc(shopId).update(data);
  }

  Stream<Shop?> watchShopByOwner(String ownerUid) {
    return _shopsRef
        .where('ownerUid', isEqualTo: ownerUid)
        .limit(1)
        .snapshots()
        .map((snap) =>
            snap.docs.isEmpty ? null : Shop.fromFirestore(snap.docs.first));
  }
}
