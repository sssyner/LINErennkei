import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/shop_provider.dart';
import 'qr_display_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _lineUrlController = TextEditingController();
  final _pointsController = TextEditingController();

  @override
  void dispose() {
    _lineUrlController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(currentShopProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Shop info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('店舗情報', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.store),
                    title: Text(shop?.name ?? ''),
                    subtitle: const Text('店名'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // QR Code
          Card(
            child: ListTile(
              leading: const Icon(Icons.qr_code),
              title: const Text('来店QRコード表示'),
              subtitle: const Text('店頭に設置するQRコード'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                _showQrDialog(context, shop?.name ?? '');
              },
            ),
          ),
          const SizedBox(height: 16),

          // Points setting
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ポイント設定', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('1来店 = '),
                      SizedBox(
                        width: 60,
                        child: TextField(
                          controller: _pointsController
                            ..text = '${shop?.pointsPerVisit ?? 1}',
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          ),
                        ),
                      ),
                      const Text(' ポイント'),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: () async {
                          final points = int.tryParse(_pointsController.text);
                          if (points == null || points < 1 || shop == null) return;
                          await ref.read(shopServiceProvider).updateShop(
                            shop.id,
                            {'pointsPerVisit': points},
                          );
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('保存しました')),
                            );
                          }
                        },
                        child: const Text('保存'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // LINE settings
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('LINE連携', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.vpn_key),
                    title: const Text('Channel Secret'),
                    subtitle: Text(
                      shop?.lineChannelSecret.isNotEmpty == true ? '設定済み' : '未設定',
                      style: TextStyle(
                        color: shop?.lineChannelSecret.isNotEmpty == true ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.token),
                    title: const Text('Access Token'),
                    subtitle: Text(
                      shop?.lineAccessToken.isNotEmpty == true ? '設定済み' : '未設定',
                      style: TextStyle(
                        color: shop?.lineAccessToken.isNotEmpty == true ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Logout
          OutlinedButton.icon(
            onPressed: () => ref.read(authServiceProvider).signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('ログアウト'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );
  }

  void _showQrDialog(BuildContext context, String shopName) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('LINE友だち追加URL'),
          content: TextField(
            controller: _lineUrlController,
            decoration: const InputDecoration(
              hintText: 'https://line.me/R/ti/p/@xxxxx',
              labelText: 'LINE友だち追加URL',
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('キャンセル')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                if (_lineUrlController.text.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QrDisplayScreen(
                        shopName: shopName,
                        lineUrl: _lineUrlController.text,
                      ),
                    ),
                  );
                }
              },
              child: const Text('QR表示'),
            ),
          ],
        );
      },
    );
  }
}
