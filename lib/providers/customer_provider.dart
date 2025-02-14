import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer.dart';
import '../models/visit.dart';
import '../models/donation.dart';
import '../services/customer_service.dart';
import 'shop_provider.dart';

final customerServiceProvider = Provider((ref) => CustomerService());

final customersProvider = StreamProvider<List<Customer>>((ref) {
  final shopId = ref.watch(shopIdProvider);
  if (shopId == null) return Stream.value([]);
  return ref.watch(customerServiceProvider).watchCustomers(shopId);
});

final customerProvider =
    StreamProvider.family<Customer?, String>((ref, customerId) {
  final shopId = ref.watch(shopIdProvider);
  if (shopId == null) return Stream.value(null);
  return ref.watch(customerServiceProvider).watchCustomer(shopId, customerId);
});

final customerVisitsProvider =
    StreamProvider.family<List<Visit>, String>((ref, customerId) {
  final shopId = ref.watch(shopIdProvider);
  if (shopId == null) return Stream.value([]);
  return ref
      .watch(customerServiceProvider)
      .watchVisits(shopId, customerId: customerId);
});

final customerDonationsProvider =
    StreamProvider.family<List<Donation>, String>((ref, customerId) {
  final shopId = ref.watch(shopIdProvider);
  if (shopId == null) return Stream.value([]);
  return ref
      .watch(customerServiceProvider)
      .watchDonations(shopId, customerId: customerId);
});
