import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/cart_provider.dart';
import 'widgets/card_payment_section.dart';
import '../../core/data/aba_payment_events.dart';
import '../../core/data/motocar_api.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';

enum DeliveryPartner { vireakBuntham, jnt }

enum PaymentMethod { abaKhqr, card }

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

String? _paymentReferenceFrom(dynamic value) {
  if (value is Map) {
    for (final key in const [
      'tranId',
      'tran_id',
      'transactionId',
      'transaction_id',
      'paymentReference',
      'payment_reference',
      'reference',
    ]) {
      final candidate = value[key];
      if (candidate != null && candidate.toString().trim().isNotEmpty) {
        return candidate.toString().trim();
      }
    }
    for (final nested in value.values) {
      final found = _paymentReferenceFrom(nested);
      if (found != null) return found;
    }
  } else if (value is List) {
    for (final nested in value) {
      final found = _paymentReferenceFrom(nested);
      if (found != null) return found;
    }
  }
  return null;
}

const _pendingPaymentStorageKey = 'motocar_pending_payment_v1';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _deliveryFormKey = GlobalKey<FormState>();
  final _cardFormKey = GlobalKey<FormState>();
  final _phoneFieldKey = GlobalKey<FormFieldState<String>>();
  final _phoneFocusNode = FocusNode();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _houseController = TextEditingController();
  final _streetController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();
  String _province = _cambodianProvinces.first;
  DeliveryPartner _deliveryPartner = DeliveryPartner.vireakBuntham;
  PaymentMethod _paymentMethod = PaymentMethod.abaKhqr;
  bool _isValidatingSubmit = false;
  bool _isSubmittingOrder = false;
  bool _paymentConfirmed = false;
  String _confirmedPaymentMethod = 'khqr';
  String? _confirmedAmount;
  String? _confirmedPaymentRef;
  String? _pendingSessionId;
  String? _pendingStatusUrl;
  String? _pendingSessionAmount;
  String? _orderSubmissionError;

  @override
  void initState() {
    super.initState();
    _phoneFocusNode.addListener(_onPhoneFocusChanged);
    _restorePaymentState();
  }

  void _onPhoneFocusChanged() {
    if (!_phoneFocusNode.hasFocus && _phoneController.text.trim().isNotEmpty) {
      _phoneFieldKey.currentState?.validate();
    }
  }

  Future<void> _restorePaymentState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_pendingPaymentStorageKey);
      if (raw == null || raw.isEmpty || !mounted) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      final confirmed = decoded['confirmed'] == true;
      final sessionId = decoded['sessionId']?.toString();
      final statusUrl = decoded['statusUrl']?.toString();
      final amount = decoded['amount']?.toString();
      final paymentRef =
          decoded['paymentReference']?.toString() ??
          decoded['orderId']?.toString();
      final savedPaymentMethod = decoded['paymentMethod']?.toString();

      if (confirmed) {
        setState(() {
          _paymentConfirmed = true;
          _confirmedPaymentMethod =
              savedPaymentMethod == 'card' ? 'card' : 'khqr';
          _paymentMethod = _confirmedPaymentMethod == 'card'
              ? PaymentMethod.card
              : PaymentMethod.abaKhqr;
          _confirmedAmount = amount;
          _confirmedPaymentRef = paymentRef;
          _pendingSessionId = sessionId;
          _pendingStatusUrl = statusUrl;
          _pendingSessionAmount = amount;
          if (_nameController.text.isEmpty && decoded['recipientName'] is String) {
            _nameController.text = decoded['recipientName'] as String;
          }
          if (_phoneController.text.isEmpty && decoded['deliveryPhone'] is String) {
            _phoneController.text = decoded['deliveryPhone'] as String;
          }
          if (_houseController.text.isEmpty && decoded['houseNumber'] is String) {
            _houseController.text = decoded['houseNumber'] as String;
          }
          if (_streetController.text.isEmpty && decoded['street'] is String) {
            _streetController.text = decoded['street'] as String;
          }
          if (_landmarkController.text.isEmpty && decoded['landmark'] is String) {
            _landmarkController.text = decoded['landmark'] as String;
          }
          final savedProvince = decoded['province']?.toString();
          if (savedProvince != null &&
              _cambodianProvinces.contains(savedProvince)) {
            _province = savedProvince;
          }
          final savedPartner = decoded['deliveryPartner']?.toString();
          if (savedPartner == DeliveryPartner.jnt.name) {
            _deliveryPartner = DeliveryPartner.jnt;
          } else if (savedPartner == DeliveryPartner.vireakBuntham.name) {
            _deliveryPartner = DeliveryPartner.vireakBuntham;
          }
        });
      } else if (sessionId != null && sessionId.isNotEmpty) {
        setState(() {
          _pendingSessionId = sessionId;
          _pendingStatusUrl = statusUrl;
          _pendingSessionAmount = amount;
        });
      }
    } catch (_) {
      // Best-effort restore when local storage is unavailable.
    }
  }

  Future<void> _persistPaymentState({
    required bool confirmed,
    String? sessionId,
    String? statusUrl,
    String? orderId,
    String? amount,
    String? paymentReference,
    String? paymentMethod,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _pendingPaymentStorageKey,
        jsonEncode({
          'confirmed': confirmed,
          'sessionId': ?sessionId,
          'statusUrl': ?statusUrl,
          'orderId': ?orderId,
          'amount': ?amount,
          'paymentReference': ?paymentReference,
          'paymentMethod': ?paymentMethod,
          if (confirmed) ...{
            'recipientName': _nameController.text.trim(),
            'deliveryPhone': _phoneController.text.trim(),
            'houseNumber': _houseController.text.trim(),
            'street': _streetController.text.trim(),
            'province': _province,
            'landmark': _landmarkController.text.trim(),
            'deliveryPartner': _deliveryPartner.name,
          },
        }),
      );
    } catch (_) {
      // Ignore storage errors; in-memory state still tracks the payment.
    }
  }

  Future<void> _clearPersistedPaymentState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pendingPaymentStorageKey);
    } catch (_) {
      // Best-effort cleanup.
    }
  }

  bool _validateDeliveryForm() {
    _isValidatingSubmit = true;
    try {
      return _deliveryFormKey.currentState?.validate() ?? false;
    } finally {
      _isValidatingSubmit = false;
    }
  }

  @override
  void dispose() {
    _phoneFocusNode.removeListener(_onPhoneFocusChanged);
    _phoneFocusNode.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _houseController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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

              // Payment Method Selection (ABA KHQR / Card - Visa & Mastercard)
              const Text(
                'Payment Method',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              _paymentMethodTile(
                method: PaymentMethod.abaKhqr,
                icon: Icons.qr_code_2,
                iconColor: AppColors.crimson,
                title: 'ABA PAY · KHQR',
                subtitle:
                    'Scan and pay securely with ABA or another supported banking app.',
                trailing: const CardBrandPill(
                  label: 'KHQR',
                  color: AppColors.crimson,
                ),
              ),
              const SizedBox(height: 8),
              _paymentMethodTile(
                method: PaymentMethod.card,
                icon: Icons.credit_card_rounded,
                iconColor: const Color(0xFF1D4ED8),
                title: 'Credit / Debit Card',
                subtitle: 'Pay securely with Visa, Mastercard, or UnionPay.',
                trailing: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CardBrandPill(label: 'VISA', color: Color(0xFF1D4ED8)),
                    SizedBox(width: 4),
                    CardBrandPill(label: 'MC', color: AppColors.racingOrange),
                  ],
                ),
              ),
              if (_paymentMethod == PaymentMethod.card &&
                  !_paymentConfirmed) ...[
                const SizedBox(height: 12),
                CardPaymentForm(
                  formKey: _cardFormKey,
                  holderController: _cardHolderController,
                  numberController: _cardNumberController,
                  expiryController: _cardExpiryController,
                  cvvController: _cardCvvController,
                  enabled: !_isSubmittingOrder,
                ),
              ],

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_paymentConfirmed) ...[
                  _buildConfirmedPaymentBanner(
                    colorScheme,
                    grandTotal: grandTotal,
                  ),
                  const SizedBox(height: 10),
                ] else if (_paymentMethod == PaymentMethod.abaKhqr &&
                    _pendingSessionId != null &&
                    _pendingSessionAmount ==
                        grandTotal.toStringAsFixed(2)) ...[
                  _buildVerifyPendingBanner(colorScheme, grandTotal),
                  const SizedBox(height: 8),
                ],
                ElevatedButton(
                  onPressed: _isSubmittingOrder
                      ? null
                      : _paymentConfirmed &&
                            (_confirmedAmount == null ||
                                _confirmedAmount ==
                                    grandTotal.toStringAsFixed(2))
                      ? () => _submitPaidOrder(context, grandTotal)
                      : () => _handleCheckout(context, grandTotal),
                  child: Text(
                    _isSubmittingOrder
                        ? (_paymentConfirmed
                              ? 'Submitting your order…'
                              : _paymentMethod == PaymentMethod.card
                              ? 'Processing Card Payment…'
                              : 'Connecting to ABA PAY…')
                        : (_paymentConfirmed &&
                                  (_confirmedAmount == null ||
                                      _confirmedAmount ==
                                          grandTotal.toStringAsFixed(2))
                              ? 'Complete order · Payment received'
                              : _paymentMethod == PaymentMethod.card
                              ? 'Pay \$${grandTotal.toStringAsFixed(2)} · Visa / Card'
                              : 'Pay \$${grandTotal.toStringAsFixed(2)} · ABA KHQR'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliverySection(ColorScheme colorScheme) {
    return Form(
      key: _deliveryFormKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delivery Information',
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
                fieldKey: _phoneFieldKey,
                focusNode: _phoneFocusNode,
                keyboardType: TextInputType.phone,
                textCapitalization: TextCapitalization.none,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _deliveryField(
                      _houseController,
                      'House / building no.',
                      Icons.home_outlined,
                      textCapitalization: TextCapitalization.none,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _deliveryField(
                      _streetController,
                      'Street / road',
                      Icons.signpost_outlined,
                      textCapitalization: TextCapitalization.none,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _province,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Province / capital',
                  prefixIcon: Icon(Icons.map_outlined),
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
    Key? fieldKey,
    FocusNode? focusNode,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.words,
  }) {
    return TextFormField(
      key: fieldKey,
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        isDense: true,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) return 'Required';
        if (keyboardType == TextInputType.phone) {
          final digits = value.replaceAll(RegExp(r'\D'), '');
          final isInvalidPhone = digits.length < 8 || digits.length > 12;
          final showingPhoneError =
              _phoneFieldKey.currentState?.errorText ==
              'Enter a valid phone number';
          if (isInvalidPhone &&
              (_isValidatingSubmit ||
                  !_phoneFocusNode.hasFocus ||
                  showingPhoneError)) {
            return 'Enter a valid phone number';
          }
        }
        return null;
      },
    );
  }

  Widget _buildConfirmedPaymentBanner(
    ColorScheme colorScheme, {
    required double grandTotal,
  }) {
    final amountMismatch =
        _confirmedAmount != null &&
        _confirmedAmount != grandTotal.toStringAsFixed(2);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: amountMismatch
            ? colorScheme.errorContainer.withValues(alpha: 0.45)
            : Colors.green.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: amountMismatch
              ? colorScheme.error.withValues(alpha: 0.5)
              : Colors.green.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            amountMismatch
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline,
            size: 18,
            color: amountMismatch ? colorScheme.error : Colors.green,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  amountMismatch
                      ? 'Cart total changed after \$${_confirmedAmount!} payment'
                      : 'Payment confirmed${_confirmedPaymentRef != null ? ' · $_confirmedPaymentRef' : ''}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: amountMismatch ? colorScheme.error : Colors.green,
                  ),
                ),
                if (_orderSubmissionError != null && !amountMismatch) ...[
                  const SizedBox(height: 2),
                  Text(
                    _orderSubmissionError!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyPendingBanner(ColorScheme colorScheme, double grandTotal) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Already scanned the previous QR?',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: _isSubmittingOrder
                ? null
                : () => _verifyPendingPayment(context, grandTotal),
            child: const Text('Verify payment'),
          ),
        ],
      ),
    );
  }

  Widget _paymentMethodTile({
    required PaymentMethod method,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    final selected = _paymentMethod == method;
    final canSwitch = !_paymentConfirmed && !_isSubmittingOrder;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: canSwitch ? () => setState(() => _paymentMethod = method) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.racingOrange.withValues(alpha: 0.08)
              : Theme.of(context).colorScheme.surface,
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
            Icon(icon, color: iconColor, size: 22),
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
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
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
    if (!_validateDeliveryForm()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Please complete your delivery information.'),
        ),
      );
      return;
    }
    if (_paymentMethod == PaymentMethod.card) {
      await _handleCardCheckout(context, total);
      return;
    }
    await _handleAbaCheckout(context, total);
  }

  Future<void> _handleCardCheckout(BuildContext context, double total) async {
    final isCardValid = _cardFormKey.currentState?.validate() ?? false;
    if (!isCardValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Please complete your card payment details.'),
        ),
      );
      return;
    }
    final orderId = 'MC-${DateTime.now().millisecondsSinceEpoch}';
    final formattedTotal = total.toStringAsFixed(2);
    setState(() {
      _isSubmittingOrder = true;
      _orderSubmissionError = null;
    });
    try {
      final paymentRef = await showCardPaymentDialog(
        context: context,
        orderId: orderId,
        formattedTotal: formattedTotal,
        cardNumber: _cardNumberController.text,
      );
      if (!mounted || paymentRef == null) return;
      setState(() {
        _paymentConfirmed = true;
        _confirmedPaymentMethod = 'card';
        _confirmedAmount = formattedTotal;
        _confirmedPaymentRef = paymentRef;
        _orderSubmissionError = null;
        _isSubmittingOrder = false;
      });
      await _persistPaymentState(
        confirmed: true,
        orderId: orderId,
        amount: formattedTotal,
        paymentReference: paymentRef,
        paymentMethod: 'card',
      );
      if (!context.mounted) return;
      await _submitPaidOrder(context, total);
    } finally {
      if (mounted) setState(() => _isSubmittingOrder = false);
    }
  }

  Future<void> _handleAbaCheckout(BuildContext context, double total) async {
    final orderId = 'MC-${DateTime.now().millisecondsSinceEpoch}';
    final formattedTotal = total.toStringAsFixed(2);
    setState(() {
      _isSubmittingOrder = true;
      _orderSubmissionError = null;
    });
    BuildContext? paymentDialogContext;
    StreamSubscription<Map<String, dynamic>>? paymentEventSubscription;
    var dialogOpen = false;
    try {
      final paymentResponse = await ref
          .read(motocarApiProvider)
          .createAbaPayment(amount: formattedTotal, orderId: orderId);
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
      setState(() {
        _pendingSessionId = sessionId;
        _pendingStatusUrl = statusUrl;
        _pendingSessionAmount = formattedTotal;
      });
      await _persistPaymentState(
        confirmed: false,
        sessionId: sessionId,
        statusUrl: statusUrl,
        orderId: orderId,
        amount: formattedTotal,
      );
      final encodedQr = qrDataUrl.contains(',')
          ? qrDataUrl.split(',').last
          : qrDataUrl;
      final qrBytes = base64Decode(encodedQr);
      if (!mounted) return;
      setState(() => _isSubmittingOrder = false);
      dialogOpen = true;
      final paymentStatus = Completer<String>();
      if (!context.mounted) return;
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
                        '\$$formattedTotal USD',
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
                        onPressed: () async {
                          try {
                            final statusResponse = await ref
                                .read(motocarApiProvider)
                                .checkAbaPayment(
                                  sessionId,
                                  statusUrl: statusUrl,
                                )
                                .timeout(const Duration(seconds: 3));
                            final status = _paymentStatusFrom(statusResponse);
                            if (_isPaidStatus(status) &&
                                !paymentStatus.isCompleted) {
                              _confirmedPaymentRef =
                                  _paymentReferenceFrom(statusResponse) ??
                                  orderId;
                              paymentStatus.complete(status);
                              return;
                            }
                          } catch (_) {
                            // Allow manual close when offline/unpaid.
                          }
                          if (!dialogOpen) return;
                          dialogOpen = false;
                          if (ctx.mounted) Navigator.pop(ctx);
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
      paymentEventSubscription = eventsUrl == null || eventsUrl.isEmpty
          ? null
          : listenForAbaPaymentEvents(eventsUrl).listen((event) {
              final status = _paymentStatusFrom(event);
              if ((_isPaidStatus(status) || _isFailedStatus(status)) &&
                  !paymentStatus.isCompleted) {
                _confirmedPaymentRef =
                    _paymentReferenceFrom(event) ?? _confirmedPaymentRef;
                paymentStatus.complete(status);
              }
            }, onError: (Object _) {});

      var pollCount = 0;
      while (dialogOpen && mounted && !paymentStatus.isCompleted) {
        await Future.any<void>([
          Future<void>.delayed(const Duration(seconds: 2)),
          paymentStatus.future.then((_) {}),
        ]);
        if (!dialogOpen || !mounted || paymentStatus.isCompleted) break;
        // The event stream is the primary signal. Poll statusUrl as a fallback
        // so mobile clients and dropped browser events still complete checkout.
        pollCount++;
        if (eventsUrl == null || eventsUrl.isEmpty || pollCount % 2 == 0) {
          try {
            final statusResponse = await ref
                .read(motocarApiProvider)
                .checkAbaPayment(sessionId, statusUrl: statusUrl);
            final status = _paymentStatusFrom(statusResponse);
            if ((_isPaidStatus(status) || _isFailedStatus(status)) &&
                !paymentStatus.isCompleted) {
              _confirmedPaymentRef =
                  _paymentReferenceFrom(statusResponse) ?? _confirmedPaymentRef;
              paymentStatus.complete(status);
            }
          } catch (_) {
            // Keep polling while the QR dialog remains open.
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
          final refCode = _confirmedPaymentRef ?? orderId;
          setState(() {
            _paymentConfirmed = true;
            _confirmedPaymentMethod = 'khqr';
            _confirmedAmount = formattedTotal;
            _confirmedPaymentRef = refCode;
            _orderSubmissionError = null;
          });
          await _persistPaymentState(
            confirmed: true,
            sessionId: sessionId,
            statusUrl: statusUrl,
            orderId: orderId,
            amount: formattedTotal,
            paymentReference: refCode,
            paymentMethod: 'khqr',
          );
          if (!context.mounted) return;
          await _submitPaidOrder(context, total);
        } else {
          await _clearPersistedPaymentState();
          if (mounted) {
            setState(() {
              _pendingSessionId = null;
              _pendingStatusUrl = null;
              _pendingSessionAmount = null;
            });
          }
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
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(error.toString()),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmittingOrder = false);
    }
  }

  Future<void> _verifyPendingPayment(
    BuildContext context,
    double grandTotal,
  ) async {
    final sessionId = _pendingSessionId;
    if (sessionId == null || _isSubmittingOrder) return;
    setState(() => _isSubmittingOrder = true);
    try {
      final statusResponse = await ref
          .read(motocarApiProvider)
          .checkAbaPayment(sessionId, statusUrl: _pendingStatusUrl);
      final status = _paymentStatusFrom(statusResponse);
      if (!mounted) return;
      if (_isPaidStatus(status)) {
        final amount = _pendingSessionAmount ?? grandTotal.toStringAsFixed(2);
        final refCode = _paymentReferenceFrom(statusResponse) ?? sessionId;
        setState(() {
          _paymentConfirmed = true;
          _confirmedPaymentMethod = 'khqr';
          _confirmedAmount = amount;
          _confirmedPaymentRef = refCode;
          _orderSubmissionError = null;
          _isSubmittingOrder = false;
        });
        await _persistPaymentState(
          confirmed: true,
          sessionId: sessionId,
          statusUrl: _pendingStatusUrl,
          orderId: sessionId,
          amount: amount,
          paymentReference: refCode,
          paymentMethod: 'khqr',
        );
        if (!context.mounted) return;
        await _submitPaidOrder(context, grandTotal);
      } else if (_isFailedStatus(status)) {
        await _clearPersistedPaymentState();
        if (mounted) {
          setState(() {
            _pendingSessionId = null;
            _pendingStatusUrl = null;
            _pendingSessionAmount = null;
          });
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text('Payment $status. Please tap Pay for a new QR.'),
            ),
          );
        }
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              'Payment not confirmed yet. Tap Pay to scan the QR code.',
            ),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(error.toString()),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmittingOrder = false);
    }
  }

  Future<void> _submitPaidOrder(BuildContext context, double grandTotal) async {
    if (_isSubmittingOrder) return;
    if (!_validateDeliveryForm()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Please complete your delivery information.'),
        ),
      );
      return;
    }
    if (_confirmedAmount != null &&
        _confirmedAmount != grandTotal.toStringAsFixed(2)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Paid amount (\$$_confirmedAmount) does not match current total (\$${grandTotal.toStringAsFixed(2)}).',
          ),
        ),
      );
      return;
    }
    setState(() {
      _isSubmittingOrder = true;
      _orderSubmissionError = null;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
          content: Text('Payment confirmed. Placing your order…'),
        ),
      );
    try {
      final result = await ref
          .read(motocarApiProvider)
          .createOrder(
            items: ref.read(cartProvider),
            paymentMethod: _confirmedPaymentMethod,
            recipientName: _nameController.text.trim(),
            deliveryPhone: _phoneController.text.trim(),
            houseNumber: _houseController.text.trim(),
            street: _streetController.text.trim(),
            province: _province,
            landmark: _landmarkController.text.trim(),
            deliveryPartner: _deliveryName(_deliveryPartner),
            deliveryFee: _deliveryFees[_deliveryPartner]!,
            paymentReference: _confirmedPaymentRef,
          );
      await _clearPersistedPaymentState();
      if (!mounted) return;
      final data = result['data'];
      final order = data is Map<String, dynamic> ? data : result;
      final orderNumber =
          order['order_number'] ?? order['order_code'] ?? order['id'];
      ref.read(cartProvider.notifier).clear();
      ref.invalidate(accountOrdersProvider);
      setState(() {
        _paymentConfirmed = false;
        _confirmedPaymentMethod = 'khqr';
        _confirmedAmount = null;
        _confirmedPaymentRef = null;
        _pendingSessionId = null;
        _pendingStatusUrl = null;
        _pendingSessionAmount = null;
        _orderSubmissionError = null;
      });
      _cardHolderController.clear();
      _cardNumberController.clear();
      _cardExpiryController.clear();
      _cardCvvController.clear();
      final hasOrderNumber =
          orderNumber != null && orderNumber.toString().trim().isNotEmpty;
      if (!context.mounted) return;
      context.go(
        hasOrderNumber
            ? AppRoutes.trackOrderPath(orderNumber.toString())
            : AppRoutes.account,
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              hasOrderNumber
                  ? 'Payment received. Order $orderNumber submitted.'
                  : 'Payment received. Order submitted.',
            ),
          ),
        );
    } catch (error) {
      if (mounted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        }
        setState(() => _orderSubmissionError = error.toString());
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
