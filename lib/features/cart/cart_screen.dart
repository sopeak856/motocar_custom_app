import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/cart_provider.dart';
import '../../core/data/aba_payment_events.dart';
import '../../core/data/motocar_api.dart';
import '../../core/data/session_storage.dart';
import '../../core/providers/app_state.dart'
    show authTokenProvider, isLoggedInProvider;
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';

enum DeliveryPartner { vireakBuntham, jnt }

const _cambodianProvinces = [
  'Phnom Penh',
  'Banteay Meanchey',
  'Battambang',
  'Kampong Cham',
  'Kampong Chhnang',
  'Kampong Speu',
  'Kampong Thom',
  'Kampot',
  'Kandal',
  'Kep',
  'Koh Kong',
  'Kratie',
  'Mondulkiri',
  'Oddar Meanchey',
  'Pailin',
  'Preah Sihanouk',
  'Preah Vihear',
  'Prey Veng',
  'Pursat',
  'Ratanakiri',
  'Siem Reap',
  'Stung Treng',
  'Svay Rieng',
  'Takeo',
  'Tbong Khmum',
];

const _deliveryFees = <DeliveryPartner, double>{
  DeliveryPartner.vireakBuntham: 3.00,
  DeliveryPartner.jnt: 2.00,
};

String _paymentStatusFrom(dynamic value) {
  if (value is Map) {
    for (final key in const [
      'payment_status',
      'paymentStatus',
      'transaction_status',
      'transactionStatus',
    ]) {
      final candidate = value[key];
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim().toLowerCase().replaceAll(
          RegExp(r'[\s-]+'),
          '_',
        );
      }
    }
    for (final key in const ['data', 'payment', 'transaction', 'result']) {
      if (value.containsKey(key)) {
        final nestedStatus = _paymentStatusFrom(value[key]);
        if (nestedStatus.isNotEmpty) return nestedStatus;
      }
    }
    for (final key in const ['status', 'state']) {
      final candidate = value[key];
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim().toLowerCase().replaceAll(
          RegExp(r'[\s-]+'),
          '_',
        );
      }
    }
    for (final nested in value.values) {
      final status = _paymentStatusFrom(nested);
      if (status.isNotEmpty) return status;
    }
  } else if (value is List) {
    for (final nested in value) {
      final status = _paymentStatusFrom(nested);
      if (status.isNotEmpty) return status;
    }
  }
  return '';
}

bool _isPaidStatus(String status) => const {
  'paid',
  'success',
  'successful',
  'completed',
  'complete',
  'verified',
  'captured',
  'payment_success',
  'payment_successful',
  'payment_completed',
  'paid_successfully',
  'approved',
  'confirmed',
}.contains(status);

bool _isFailedStatus(String status) => const {
  'failed',
  'expired',
  'cancelled',
  'canceled',
  'rejected',
  'declined',
  'payment_failed',
}.contains(status);

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _deliveryFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _houseController = TextEditingController();
  final _streetController = TextEditingController();
  final _landmarkController = TextEditingController();
  String _province = _cambodianProvinces.first;
  DeliveryPartner _deliveryPartner = DeliveryPartner.vireakBuntham;
  bool _isSubmittingOrder = false;
  bool _paymentConfirmed = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _houseController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    super.dispose();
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

    final colorScheme = Theme.of(context).colorScheme;
    final partsSubtotal = items.fold<double>(
      0,
      (sum, item) => sum + item.basePrice * item.quantity,
    );
    final installCount = items
        .where((item) => item.hasCertifiedInstallation)
        .fold<int>(0, (count, item) => count + item.quantity);
    final installTotal = installCount * 25.0;
    final deliveryFee = _deliveryFees[_deliveryPartner]!;
    final grandTotal = partsSubtotal + installTotal + deliveryFee;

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

              _buildDeliverySection(colorScheme),
              const SizedBox(height: 16),

              // ABA Pay KHQR checkout
              const Text(
                'Payment Method',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.qr_code_2,
                    color: AppColors.crimson,
                  ),
                  title: const Text(
                    'ABA PAY · KHQR',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Scan and pay securely with ABA or another supported banking app.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: const Icon(
                    Icons.verified_outlined,
                    color: AppColors.racingOrange,
                  ),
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
                      const SizedBox(height: 8),
                      _SummaryRow(
                        '${_deliveryName(_deliveryPartner)} delivery',
                        '\$${deliveryFee.toStringAsFixed(2)}',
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
              onPressed: _isSubmittingOrder
                  ? null
                  : _paymentConfirmed
                  ? () => _submitPaidOrder(context)
                  : () => _handleCheckout(context, grandTotal),
              child: Text(
                _isSubmittingOrder
                    ? (_paymentConfirmed
                          ? 'Submitting your order…'
                          : 'Connecting to ABA PAY…')
                    : (_paymentConfirmed
                          ? 'Complete order · Payment received'
                          : 'Pay \$${grandTotal.toStringAsFixed(2)} · ABA KHQR'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliverySection(ColorScheme colorScheme) {
    return Form(
      key: _deliveryFormKey,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delivery information',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'Add a phone number and complete address for delivery.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 14),
              _deliveryField(
                _nameController,
                'Recipient name',
                Icons.person_outline,
              ),
              const SizedBox(height: 10),
              _deliveryField(
                _phoneController,
                'Phone number',
                Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _deliveryField(
                      _houseController,
                      'House / building no.',
                      Icons.home_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _deliveryField(
                      _streetController,
                      'Street / road',
                      Icons.signpost_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _province,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Province / capital',
                  prefixIcon: Icon(Icons.map_outlined),
                  border: OutlineInputBorder(),
                ),
                items: _cambodianProvinces
                    .map(
                      (province) => DropdownMenuItem(
                        value: province,
                        child: Text(province),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _province = value);
                },
              ),
              const SizedBox(height: 10),
              _deliveryField(
                _landmarkController,
                'Village, commune, district or landmark',
                Icons.place_outlined,
              ),
              const SizedBox(height: 14),
              const Text(
                'Delivery service',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              _deliveryPartnerTile(
                DeliveryPartner.vireakBuntham,
                'Vireak Buntham Express',
                'Inter-province parcel delivery',
              ),
              const SizedBox(height: 8),
              _deliveryPartnerTile(
                DeliveryPartner.jnt,
                'J&T Express',
                'Door-to-door parcel delivery',
              ),
              const SizedBox(height: 8),
              Text(
                'Estimated delivery fee. Final carrier charge can vary by parcel and destination.',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _deliveryField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) return 'Required';
        if (keyboardType == TextInputType.phone) {
          final digits = value.replaceAll(RegExp(r'\D'), '');
          if (digits.length < 8 || digits.length > 12) {
            return 'Enter a valid phone number';
          }
        }
        return null;
      },
    );
  }

  Widget _deliveryPartnerTile(
    DeliveryPartner partner,
    String title,
    String subtitle,
  ) {
    final selected = _deliveryPartner == partner;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _deliveryPartner = partner),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.racingOrange.withValues(alpha: 0.08)
              : null,
          border: Border.all(
            color: selected
                ? AppColors.racingOrange
                : Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.racingOrange : Colors.grey,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Text(
              '\$${_deliveryFees[partner]!.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.racingOrange,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _deliveryName(DeliveryPartner partner) => switch (partner) {
    DeliveryPartner.vireakBuntham => 'Vireak Buntham',
    DeliveryPartner.jnt => 'J&T Express',
  };

  Future<void> _handleCheckout(BuildContext context, double total) async {
    if (!(_deliveryFormKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete your delivery information.'),
        ),
      );
      return;
    }
    final orderId = 'MC-${DateTime.now().millisecondsSinceEpoch}';
    setState(() => _isSubmittingOrder = true);
    BuildContext? paymentDialogContext;
    StreamSubscription<Map<String, dynamic>>? paymentEventSubscription;
    var dialogOpen = false;
    try {
      final paymentResponse = await ref
          .read(motocarApiProvider)
          .createAbaPayment(amount: total.toStringAsFixed(2), orderId: orderId);
      final paymentData = paymentResponse['data'] is Map<String, dynamic>
          ? paymentResponse['data'] as Map<String, dynamic>
          : paymentResponse;
      final sessionId = paymentData['sessionId']?.toString();
      final statusUrl = paymentData['statusUrl']?.toString();
      final eventsUrl = paymentData['eventsUrl']?.toString();
      final qrDataUrl = paymentData['qrDataUrl']?.toString();
      if (sessionId == null || sessionId.isEmpty || qrDataUrl == null) {
        throw const FormatException('ABA Pay did not return a QR session.');
      }
      final encodedQr = qrDataUrl.contains(',')
          ? qrDataUrl.split(',').last
          : qrDataUrl;
      final qrBytes = base64Decode(encodedQr);
      if (!mounted) return;
      setState(() => _isSubmittingOrder = false);
      dialogOpen = true;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          paymentDialogContext = ctx;
          final colors = Theme.of(ctx).colorScheme;
          return Dialog(
            backgroundColor: colors.surface,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/logo.jpg',
                              width: 42,
                              height: 42,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 11),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MOTOCAR CUSTOM',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: .7,
                                  ),
                                ),
                                Text(
                                  'ABA PAY · KHQR',
                                  style: TextStyle(
                                    color: AppColors.racingOrange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.lock_outline_rounded,
                            color: colors.onSurfaceVariant,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Scan to pay',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Order $orderId',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.racingOrange.withValues(
                              alpha: .22,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Image.memory(
                          qrBytes,
                          width: 232,
                          height: 232,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox(
                            width: 232,
                            height: 232,
                            child: Center(
                              child: Text('Could not display payment QR'),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'TOTAL TO PAY',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.2,
                          color: Colors.grey,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '\$${total.toStringAsFixed(2)} USD',
                        style: const TextStyle(
                          color: AppColors.racingOrange,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.racingOrange,
                              ),
                            ),
                            SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                'Waiting for payment confirmation…',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          dialogOpen = false;
                          Navigator.pop(ctx);
                        },
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
      final paymentStatus = Completer<String>();
      paymentEventSubscription = eventsUrl == null || eventsUrl.isEmpty
          ? null
          : listenForAbaPaymentEvents(eventsUrl).listen((event) {
              final status = _paymentStatusFrom(event);
              if ((_isPaidStatus(status) || _isFailedStatus(status)) &&
                  !paymentStatus.isCompleted) {
                paymentStatus.complete(status);
              }
            }, onError: (Object _) {});

      var pollCount = 0;
      while (dialogOpen && mounted && !paymentStatus.isCompleted) {
        await Future<void>.delayed(const Duration(seconds: 2));
        if (!dialogOpen || !mounted || paymentStatus.isCompleted) break;
        // The event stream is the primary signal. Poll statusUrl as a fallback
        // so mobile clients and dropped browser events still complete checkout.
        pollCount++;
        if (eventsUrl == null || eventsUrl.isEmpty || pollCount % 2 == 0) {
          final statusResponse = await ref
              .read(motocarApiProvider)
              .checkAbaPayment(sessionId, statusUrl: statusUrl);
          final status = _paymentStatusFrom(statusResponse);
          if ((_isPaidStatus(status) || _isFailedStatus(status)) &&
              !paymentStatus.isCompleted) {
            paymentStatus.complete(status);
          }
        }
      }
      await paymentEventSubscription?.cancel();
      paymentEventSubscription = null;
      if (paymentStatus.isCompleted && mounted) {
        final status = await paymentStatus.future;
        dialogOpen = false;
        if (paymentDialogContext?.mounted == true) {
          Navigator.pop(paymentDialogContext!);
        }
        if (_isPaidStatus(status)) {
          setState(() => _paymentConfirmed = true);
          await _submitPaidOrder(context);
        } else {
          throw MotocarApiException(
            'Payment $status. Please try checkout again.',
          );
        }
      }
    } catch (error) {
      await paymentEventSubscription?.cancel();
      if (dialogOpen && paymentDialogContext?.mounted == true) {
        Navigator.pop(paymentDialogContext!);
      }
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSubmittingOrder = false);
    }
  }

  Future<void> _submitPaidOrder(BuildContext context) async {
    if (_isSubmittingOrder) return;
    setState(() => _isSubmittingOrder = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment confirmed. Placing your order…')),
    );
    try {
      final result = await ref
          .read(motocarApiProvider)
          .createOrder(
            items: ref.read(cartProvider),
            paymentMethod: 'aba_pay',
            recipientName: _nameController.text.trim(),
            deliveryPhone: _phoneController.text.trim(),
            houseNumber: _houseController.text.trim(),
            street: _streetController.text.trim(),
            province: _province,
            landmark: _landmarkController.text.trim(),
            deliveryPartner: _deliveryName(_deliveryPartner),
            deliveryFee: _deliveryFees[_deliveryPartner]!,
          );
      if (!mounted) return;
      final data = result['data'];
      final order = data is Map<String, dynamic> ? data : result;
      final orderNumber =
          order['order_number'] ?? order['order_code'] ?? order['id'];
      ref.read(cartProvider.notifier).clear();
      ref.invalidate(accountOrdersProvider);
      setState(() => _paymentConfirmed = false);
      final hasOrderNumber =
          orderNumber != null && orderNumber.toString().trim().isNotEmpty;
      context.go(
        hasOrderNumber
            ? AppRoutes.trackOrderPath(orderNumber.toString())
            : AppRoutes.account,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hasOrderNumber
                ? 'Payment received. Order $orderNumber submitted.'
                : 'Payment received. Order submitted.',
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Payment is confirmed, but order submission needs retry: $error',
            ),
            duration: const Duration(seconds: 8),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmittingOrder = false);
    }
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
