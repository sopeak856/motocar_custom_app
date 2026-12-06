import '../../shop/models/product_item.dart';

class CartItem {
  final ProductItem product;
  final int quantity;
  final bool isB2B;
  final bool hasCertifiedInstallation;

  const CartItem({
    required this.product,
    this.quantity = 1,
    this.isB2B = false,
    this.hasCertifiedInstallation = false,
  });

  double get installationFee => hasCertifiedInstallation ? 25.0 : 0.0;
  double get basePrice => isB2B ? product.b2bPrice : product.price;
  double get unitPrice => basePrice + installationFee;
  double get totalPrice => unitPrice * quantity;

  CartItem copyWith({
    ProductItem? product,
    int? quantity,
    bool? isB2B,
    bool? hasCertifiedInstallation,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      isB2B: isB2B ?? this.isB2B,
      hasCertifiedInstallation:
          hasCertifiedInstallation ?? this.hasCertifiedInstallation,
    );
  }
}
