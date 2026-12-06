import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_spec.dart';
import '../../shop/providers/shop_provider.dart';
import '../../shop/models/product_item.dart';

final productByIdProvider =
    Provider.family<ProductItem?, String>((ref, productId) {
  final products = ref.watch(allProductsProvider);
  try {
    return products.firstWhere((p) => p.id == productId);
  } catch (_) {
    return null;
  }
});

final productSpecsProvider =
    Provider.family<List<ProductSpec>, String>((ref, productId) {
  return const [
    ProductSpec(label: 'Material', value: 'High-Grade Titanium / Carbon / Forged Al'),
    ProductSpec(label: 'Country of Origin', value: 'Japan / Germany'),
    ProductSpec(label: 'Weight Savings', value: '-8.5 kg vs OEM Factory Unit'),
    ProductSpec(label: 'Warranty', value: '3-Year Manufacturer Guarantee'),
    ProductSpec(label: 'Installation Level', value: 'Bolt-on (Estimated 1.5 hrs)'),
  ];
});
