import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer.dart';
import '../models/visit.dart';
import '../models/donation.dart';

class CustomerService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference _customersRef(String shopId) =>
      _db.collection('shops').doc(shopId).collection('customers');

  CollectionReference _visitsRef(String shopId) =>
      _db.collection('shops').doc(shopId).collection('visits');

  CollectionReference _donationsRef(String shopId) =>
      _db.collection('shops').doc(shopId).collection('donations');

  Stream<List<Customer>> watchCustomers(String shopId) {
    return _customersRef(shopId)
        .orderBy('lastVisitAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Customer.fromFirestore(d)).toList());
  }

  Stream<Customer?> watchCustomer(String shopId, String customerId) {
    return _customersRef(shopId)
        .doc(customerId)
        .snapshots()
        .map((doc) => doc.exists ? Customer.fromFirestore(doc) : null);
  }

  Stream<List<Visit>> watchVisits(String shopId, {String? customerId}) {
    Query query = _visitsRef(shopId).orderBy('timestamp', descending: true);
    if (customerId != null) {
      query = query.where('customerId', isEqualTo: customerId);
    }
    return query.snapshots().map(
        (snap) => snap.docs.map((d) => Visit.fromFirestore(d)).toList());
  }

  Stream<List<Donation>> watchDonations(String shopId, {String? customerId}) {
    Query query = _donationsRef(shopId).orderBy('timestamp', descending: true);
    if (customerId != null) {
      query = query.where('customerId', isEqualTo: customerId);
    }
    return query.snapshots().map(
        (snap) => snap.docs.map((d) => Donation.fromFirestore(d)).toList());
  }

  Future<void> updateCustomer(
      String shopId, String customerId, Map<String, dynamic> data) {
    return _customersRef(shopId).doc(customerId).update(data);
  }
}
