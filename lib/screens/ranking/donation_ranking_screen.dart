import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/ranking_provider.dart';
import '../../widgets/ranking_card.dart';

class DonationRankingScreen extends ConsumerWidget {
  const DonationRankingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ranking = ref.watch(donationRankingProvider);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text('${now.month}月 応援ランキング'),
      ),
      body: ranking.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.emoji_events_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('まだ応援がありません', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  SizedBox(height: 8),
                  Text('お客さんからの投げ銭が\nここにランキング表示されます', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: ranking.length,
              itemBuilder: (context, index) {
                return RankingCard(
                  ranked: ranking[index],
                  rank: index + 1,
                );
              },
            ),
    );
  }
}
