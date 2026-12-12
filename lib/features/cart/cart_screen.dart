import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/cart_provider.dart';
import '../../core/data/motocar_api.dart';
import '../../core/data/session_storage.dart';
import '../../core/providers/app_state.dart'
    show authTokenProvider, isLoggedInProvider;
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';

enum PaymentMethod { bakongKhqr, abaPay }

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  PaymentMethod _paymentMethod = PaymentMethod.bakongKhqr;
  bool _isSubmittingOrder = false;

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(cartProvider);

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                size: 56,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              const Text(
                'Your cart is empty',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Browse fitment-verified parts or book a Phnom Penh garage install.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/shop'),
                child: const Text('Explore Parts Catalog'),
              ),
            ],
          ),
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final partsSubtotal = items.fold<double>(
      0,
      (sum, item) => sum + item.basePrice * item.quantity,
    );
    final installCount = items
        .where((item) => item.hasCertifiedInstallation)
        .fold<int>(0, (count, item) => count + item.quantity);
    final installTotal = installCount * 25.0;
    final grandTotal = partsSubtotal + installTotal;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'YOUR BUILD CART',
                style: TextStyle(
                  color: AppColors.racingOrange,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${items.length} ${items.length == 1 ? 'Item' : 'Items'} Ready for Checkout',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),

              // Cart Line Items
              ...List.generate(items.length, (index) {
                final item = items[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.title,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${item.unitPrice.toStringAsFixed(0)} each',
                                    style: const TextStyle(
                                      color: AppColors.racingOrange,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.grey,
                              ),
                              onPressed: () => ref
                                  .read(cartProvider.notifier)
                                  .removeItem(item.product.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            // Quantity Stepper
                            Container(
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: colorScheme.outlineVariant,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      Icons.remove,
                                      size: 16,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    onPressed: item.quantity > 1
                                        ? () => ref
                                              .read(cartProvider.notifier)
                                              .decrement(item.product.id)
                                        : null,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Text(
                                      '${item.quantity}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      Icons.add,
                                      size: 16,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    onPressed: () => ref
                                        .read(cartProvider.notifier)
                                        .increment(item.product.id),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '\$${item.totalPrice.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 20, color: colorScheme.outlineVariant),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          activeColor: AppColors.racingOrange,
                          value: item.hasCertifiedInstallation,
                          onChanged: (val) {
                            final notifier = ref.read(cartProvider.notifier);
                            notifier.removeItem(item.product.id);
                            notifier.addItem(
                              item.product,
                              item.isB2B,
                              quantity: item.quantity,
                              hasCertifiedInstallation: val ?? false,
                            );
                          },
                          title: const Text(
                            'Phnom Penh Certified Installation (+\$25)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 8),

              // Payment Method Selection (Bakong KHQR / ABA PAY)
              const Text(
                'Payment Method',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    RadioListTile<PaymentMethod>(
                      value: PaymentMethod.bakongKhqr,
                      groupValue: _paymentMethod,
                      activeColor: AppColors.racingOrange,
                      onChanged: (val) {
                        if (val != null) setState(() => _paymentMethod = val);
                      },
                      title: const Text(
                        'Bakong KHQR',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Instant scan with any Cambodian banking app',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      secondary: const Icon(
                        Icons.qr_code_2,
                        color: AppColors.crimson,
                      ),
                    ),
                    Divider(height: 1, color: colorScheme.outlineVariant),
                    RadioListTile<PaymentMethod>(
                      value: PaymentMethod.abaPay,
                      groupValue: _paymentMethod,
                      activeColor: AppColors.racingOrange,
                      onChanged: (val) {
                        if (val != null) setState(() => _paymentMethod = val);
                      },
                      title: const Text(
                        'ABA PAY',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Deep-link directly to ABA Mobile',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      secondary: const Icon(
                        Icons.account_balance_wallet,
                        color: AppColors.electricCyan,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Order Summary Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _SummaryRow(
                        'Parts Subtotal',
                        '\$${partsSubtotal.toStringAsFixed(0)}',
                      ),
                      const SizedBox(height: 8),
                      _SummaryRow(
                        'Phnom Penh Installation ($installCount × \$25)',
                        '\$${installTotal.toStringAsFixed(0)}',
                      ),
                      Divider(height: 20, color: colorScheme.outlineVariant),
                      _SummaryRow(
                        'Total Due',
                        '\$${grandTotal.toStringAsFixed(0)}',
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Sticky Checkout Button
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
          ),
          child: SafeArea(
            top: false,
            child: ElevatedButton(
              onPressed: () => _handleCheckout(context, grandTotal),
              child: Text(
                _paymentMethod == PaymentMethod.bakongKhqr
                    ? 'Pay \$${grandTotal.toStringAsFixed(0)} via Bakong KHQR'
                    : 'Pay \$${grandTotal.toStringAsFixed(0)} via ABA PAY',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleCheckout(BuildContext context, double total) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text(
          _paymentMethod == PaymentMethod.bakongKhqr
              ? 'Scan Bakong KHQR'
              : 'ABA PAY Checkout',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.qr_code_2,
                size: 120,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Amount: \$${total.toStringAsFixed(0)} USD',
              style: const TextStyle(
                color: AppColors.racingOrange,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _isSubmittingOrder
                ? null
                : () async {
                    setState(() => _isSubmittingOrder = true);
                    try {
                      final result = await ref
                          .read(motocarApiProvider)
                          .createOrder(
                            items: ref.read(cartProvider),
                            paymentMethod:
                                _paymentMethod == PaymentMethod.bakongKhqr
                                ? 'khqr'
                                : 'aba_pay',
                          );
                      if (!mounted || !ctx.mounted) return;
                      final data = result['data'];
                      final order = data is Map<String, dynamic>
                          ? data
                          : result;
                      final orderNumber =
                          order['order_number'] ??
                          order['order_code'] ??
                          order['id'];
                      ref.read(cartProvider.notifier).clear();
                      ref.invalidate(accountOrdersProvider);
                      Navigator.pop(ctx);
                      final hasOrderNumber = orderNumber != null &&
                          orderNumber.toString().trim().isNotEmpty;
                      context.go(
                        hasOrderNumber
                            ? AppRoutes.trackOrderPath(orderNumber.toString())
                            : AppRoutes.account,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            hasOrderNumber
                                ? 'Order $orderNumber submitted. Loading tracking status.'
                                : 'Order submitted. Check your account order history for its number.',
                          ),
                        ),
                      );
                    } catch (error) {
                      if (!mounted) return;
                      if (error is MotocarApiException &&
                          error.statusCode == 401) {
                        await clearAuthToken();
                        if (!mounted || !ctx.mounted) return;
                        ref.read(authTokenProvider.notifier).state = null;
                        ref.read(isLoggedInProvider.notifier).state = false;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Your session expired. Please sign in again.',
                            ),
                          ),
                        );
                        return;
                      }
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(error.toString())));
                    } finally {
                      if (mounted) setState(() => _isSubmittingOrder = false);
                    }
                  },
            child: Text(_isSubmittingOrder ? 'Submitting...' : 'Confirm Order'),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _SummaryRow(this.label, this.value, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 13,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.normal,
            color: isTotal ? null : Colors.grey,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 14,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
            color: isTotal ? AppColors.racingOrange : null,
          ),
        ),
      ],
    );
  }
}
