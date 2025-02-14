import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/customer_provider.dart';
import '../chat/chat_screen.dart';

class CustomerDetailScreen extends ConsumerWidget {
  final String customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(customerProvider(customerId));
    final visitsAsync = ref.watch(customerVisitsProvider(customerId));
    final donationsAsync = ref.watch(customerDonationsProvider(customerId));

    return customerAsync.when(
      data: (customer) {
        if (customer == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('常連さんが見つかりません')),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(customer.displayName)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile header
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: customer.pictureUrl.isNotEmpty
                              ? CachedNetworkImageProvider(customer.pictureUrl)
                              : null,
                          child: customer.pictureUrl.isEmpty
                              ? Text(customer.displayName[0], style: const TextStyle(fontSize: 32))
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Text(customer.displayName, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _statItem(context, '${customer.points}', 'ポイント'),
                            _statItem(context, '${customer.totalVisits}', '来店回数'),
                            _statItem(context, '${customer.totalDonation}円', '応援合計'),
                          ],
                        ),
                        if (customer.lastVisitAt != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            '最終来店: ${DateFormat('yyyy/M/d HH:mm').format(customer.lastVisitAt!)}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Chat button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          customerId: customer.id,
                          customerName: customer.displayName,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.chat),
                    label: const Text('チャットする'),
                  ),
                ),
                const SizedBox(height: 16),
                // Visit history
                _sectionHeader(context, '来店履歴'),
                visitsAsync.when(
                  data: (visits) {
                    if (visits.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('来店履歴はありません'));
                    return Column(
                      children: visits.take(10).map((v) => ListTile(
                        leading: const Icon(Icons.login, color: Colors.green),
                        title: Text('+${v.pointsEarned}ポイント'),
                        trailing: Text(DateFormat('M/d HH:mm').format(v.timestamp), style: const TextStyle(color: Colors.grey)),
                      )).toList(),
                    );
                  },
                  loading: () => const CircularProgressIndicator(),
                  error: (e, _) => Text('$e'),
                ),
                const SizedBox(height: 16),
                // Donation history
                _sectionHeader(context, '応援（投げ銭）履歴'),
                donationsAsync.when(
                  data: (donations) {
                    if (donations.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('応援履歴はありません'));
                    return Column(
                      children: donations.take(10).map((d) => ListTile(
                        leading: const Icon(Icons.favorite, color: Colors.red),
                        title: Text('${d.amount}円'),
                        trailing: Text(DateFormat('M/d HH:mm').format(d.timestamp), style: const TextStyle(color: Colors.grey)),
                      )).toList(),
                    );
                  },
                  loading: () => const CircularProgressIndicator(),
                  error: (e, _) => Text('$e'),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(), body: Center(child: Text('エラー: $e'))),
    );
  }

  Widget _statItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
