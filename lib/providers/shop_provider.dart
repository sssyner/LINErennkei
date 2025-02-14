import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/shop.dart';
import '../services/shop_service.dart';
import 'auth_provider.dart';

final shopServiceProvider = Provider((ref) => ShopService());

final currentShopProvider = StreamProvider<Shop?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return ref.watch(shopServiceProvider).watchShopByOwner(user.uid);
});

final shopIdProvider = Provider<String?>((ref) {
  return ref.watch(currentShopProvider).value?.id;
});
