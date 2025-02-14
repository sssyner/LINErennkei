import 'package:flutter/material.dart';
import '../providers/ranking_provider.dart';

class RankingCard extends StatelessWidget {
  final RankedCustomer ranked;
  final int rank;

  const RankingCard({super.key, required this.ranked, required this.rank});

  Widget _buildRankBadge() {
    if (rank <= 3) {
      final colors = [Colors.amber, Colors.grey.shade400, Colors.brown.shade300];
      return CircleAvatar(
        radius: 18,
        backgroundColor: colors[rank - 1],
        child: Icon(Icons.emoji_events, color: Colors.white, size: 20),
      );
    }
    return CircleAvatar(
      radius: 18,
      backgroundColor: Colors.grey.shade200,
      child: Text('$rank', style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: _buildRankBadge(),
        title: Text(ranked.customerName, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Text(
          '${ranked.totalDonation.toStringAsFixed(0)}円',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: rank <= 3 ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
      ),
    );
  }
}
