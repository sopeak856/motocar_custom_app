import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_state.dart';
import '../../core/theme/app_colors.dart';


enum PaymentMethod { bakongKhqr, abaPay }

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  PaymentMethod _paymentMethod = PaymentMethod.bakongKhqr;

  void _updateItem(int index, CartItem updated) {
    final list = [...ref.read(cartProvider)];
    list[index] = updated;
    ref.read(cartProvider.notifier).state = list;
  }

  void _removeItem(int index) {
    final list = [...ref.read(cartProvider)]..removeAt(index);
    ref.read(cartProvider.notifier).state = list;
  }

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

    final partsSubtotal = items.fold<double>(
      0,
      (sum, item) => sum + (item.unitPrice * item.quantity),
    );
    final installCount =
        items.where((item) => item.includePhnomPenhInstall).length;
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
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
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
                                    item.title,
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
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.grey),
                              onPressed: () => _removeItem(index),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            // Quantity Stepper
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.obsidianBg,
                                borderRadius: BorderRadius.circular(8),
                                border:
                                    Border.all(color: AppColors.borderSlate),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.remove, size: 16),
                                    onPressed: item.quantity > 1
                                        ? () => _updateItem(
                                              index,
                                              CartItem(
                                                slug: item.slug,
                                                title: item.title,
                                                unitPrice: item.unitPrice,
                                                quantity: item.quantity - 1,
                                                includePhnomPenhInstall: item
                                                    .includePhnomPenhInstall,
                                              ),
                                            )
                                        : null,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    child: Text(
                                      '${item.quantity}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.add, size: 16),
                                    onPressed: () => _updateItem(
                                      index,
                                      CartItem(
                                        slug: item.slug,
                                        title: item.title,
                                        unitPrice: item.unitPrice,
                                        quantity: item.quantity + 1,
                                        includePhnomPenhInstall:
                                            item.includePhnomPenhInstall,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '\$${item.lineTotal.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20, color: AppColors.borderSlate),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          activeColor: AppColors.racingOrange,
                          value: item.includePhnomPenhInstall,
                          onChanged: (val) => _updateItem(
                            index,
                            CartItem(
                              slug: item.slug,
                              title: item.title,
                              unitPrice: item.unitPrice,
                              quantity: item.quantity,
                              includePhnomPenhInstall: val ?? false,
                            ),
                          ),
                          title: const Text(
                            'Phnom Penh Certified Installation (+\$25)',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600),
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
                      secondary: const Icon(Icons.qr_code_2,
                          color: AppColors.crimson),
                    ),
                    const Divider(height: 1, color: AppColors.borderSlate),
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
                      secondary: const Icon(Icons.account_balance_wallet,
                          color: AppColors.electricCyan),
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
                      const Divider(height: 20, color: AppColors.borderSlate),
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
          decoration: const BoxDecoration(
            color: AppColors.cardSlate,
            border: Border(top: BorderSide(color: AppColors.borderSlate)),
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
    final trackingCode =
        'MCC-2026-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardSlate,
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
            const SizedBox(height: 6),
            Text(
              'Order ID: $trackingCode',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(cartProvider.notifier).state = const [];
              Navigator.pop(ctx);
              context.go('/track');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Order $trackingCode confirmed!'),
                ),
              );
            },
            child: const Text('Confirm Payment'),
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