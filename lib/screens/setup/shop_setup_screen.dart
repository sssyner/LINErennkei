import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/shop.dart';
import '../../providers/auth_provider.dart';
import '../../providers/shop_provider.dart';

class ShopSetupScreen extends ConsumerStatefulWidget {
  const ShopSetupScreen({super.key});

  @override
  ConsumerState<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends ConsumerState<ShopSetupScreen> {
  final _nameController = TextEditingController();
  final _secretController = TextEditingController();
  final _tokenController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _secretController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _createShop() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _error = '店名を入力してください');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) return;
      await ref.read(shopServiceProvider).createShop(Shop(
        id: '',
        name: _nameController.text.trim(),
        ownerUid: user.uid,
        lineChannelSecret: _secretController.text.trim(),
        lineAccessToken: _tokenController.text.trim(),
      ));
    } catch (e) {
      setState(() => _error = '店舗作成に失敗しました');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('店舗セットアップ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('お店の情報を登録', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('LINE Messaging APIの設定は後からでもOKです'),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '店名 *',
                prefixIcon: Icon(Icons.store),
                hintText: '例: 居酒屋 さくら',
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            Text('LINE連携設定（任意）', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text('LINE Developers Consoleから取得できます', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            TextField(
              controller: _secretController,
              decoration: const InputDecoration(
                labelText: 'Channel Secret',
                prefixIcon: Icon(Icons.vpn_key),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _tokenController,
              decoration: const InputDecoration(
                labelText: 'Channel Access Token',
                prefixIcon: Icon(Icons.token),
              ),
              maxLines: 3,
              minLines: 1,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _createShop,
                child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('店舗を登録'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
