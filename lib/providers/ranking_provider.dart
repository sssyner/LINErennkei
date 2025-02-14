import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/donation.dart';
import 'customer_provider.dart';
import 'shop_provider.dart';

class RankedCustomer {
  final String customerId;
  final String customerName;
  final int totalDonation;

  RankedCustomer({
    required this.customerId,
    required this.customerName,
    required this.totalDonation,
  });
}

final allDonationsProvider = StreamProvider<List<Donation>>((ref) {
  final shopId = ref.watch(shopIdProvider);
  if (shopId == null) return Stream.value([]);
  return ref.watch(customerServiceProvider).watchDonations(shopId);
});

final donationRankingProvider = Provider<List<RankedCustomer>>((ref) {
  final donations = ref.watch(allDonationsProvider).value ?? [];
  final now = DateTime.now();
  final thisMonth = donations.where((d) =>
      d.timestamp.year == now.year && d.timestamp.month == now.month);

  final totals = <String, RankedCustomer>{};
  for (final d in thisMonth) {
    final existing = totals[d.customerId];
    if (existing != null) {
      totals[d.customerId] = RankedCustomer(
        customerId: d.customerId,
        customerName: d.customerName,
        totalDonation: existing.totalDonation + d.amount,
      );
    } else {
      totals[d.customerId] = RankedCustomer(
        customerId: d.customerId,
        customerName: d.customerName,
        totalDonation: d.amount,
      );
    }
  }

  final ranked = totals.values.toList()
    ..sort((a, b) => b.totalDonation.compareTo(a.totalDonation));
  return ranked;
});
