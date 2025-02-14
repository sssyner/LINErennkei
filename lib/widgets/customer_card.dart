import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/customer.dart';

class CustomerCard extends StatelessWidget {
  final Customer customer;
  final VoidCallback? onTap;
  final Widget? trailing;

  const CustomerCard({
    super.key,
    required this.customer,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          radius: 24,
          backgroundImage: customer.pictureUrl.isNotEmpty
              ? CachedNetworkImageProvider(customer.pictureUrl)
              : null,
          child: customer.pictureUrl.isEmpty
              ? Text(customer.displayName.isNotEmpty ? customer.displayName[0] : '?')
              : null,
        ),
        title: Text(customer.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${customer.points}pt / ${customer.totalVisits}回来店'),
        trailing: trailing,
      ),
    );
  }
}
