import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';

enum CardBrand { visa, mastercard, unionPay, unknown }

String cardDigitsOnly(String input) => input.replaceAll(RegExp(r'\D'), '');

CardBrand detectCardBrand(String input) {
  final digits = cardDigitsOnly(input);
  if (digits.startsWith('4')) return CardBrand.visa;
  if (digits.length >= 2) {
    final prefix2 = int.tryParse(digits.substring(0, 2)) ?? 0;
    if (prefix2 >= 51 && prefix2 <= 55) return CardBrand.mastercard;
    if (digits.startsWith('62')) return CardBrand.unionPay;
  }
  if (digits.length >= 4) {
    final prefix4 = int.tryParse(digits.substring(0, 4)) ?? 0;
    if (prefix4 >= 2221 && prefix4 <= 2720) return CardBrand.mastercard;
  }
  return CardBrand.unknown;
}

String cardBrandLabel(CardBrand brand) => switch (brand) {
  CardBrand.visa => 'VISA',
  CardBrand.mastercard => 'MASTERCARD',
  CardBrand.unionPay => 'UNIONPAY',
  CardBrand.unknown => 'CARD',
};

bool isValidLuhn(String input) {
  final digits = cardDigitsOnly(input);
  if (digits.length < 13 || digits.length > 19) return false;
  var sum = 0;
  var alternate = false;
  for (var i = digits.length - 1; i >= 0; i--) {
    var n = int.parse(digits[i]);
    if (alternate) {
      n *= 2;
      if (n > 9) n -= 9;
    }
    sum += n;
    alternate = !alternate;
  }
  return sum % 10 == 0;
}

String? validateCardHolder(String? value) {
  final trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) return 'Required';
  if (trimmed.length < 2) return 'Enter cardholder name';
  return null;
}

String? validateCardNumber(String? value) {
  final digits = cardDigitsOnly(value ?? '');
  if (digits.isEmpty) return 'Required';
  if (!isValidLuhn(digits)) return 'Enter a valid card number';
  return null;
}

String? validateCardExpiry(String? value, {DateTime? now}) {
  final trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) return 'Required';
  final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(trimmed);
  if (match == null) return 'Use MM/YY';
  final month = int.parse(match.group(1)!);
  final year = 2000 + int.parse(match.group(2)!);
  if (month < 1 || month > 12) return 'Invalid month';
  final current = now ?? DateTime.now();
  if (year < current.year ||
      (year == current.year && month < current.month)) {
    return 'Card expired';
  }
  return null;
}

String? validateCardCvv(String? value) {
  final digits = cardDigitsOnly(value ?? '');
  if (digits.isEmpty) return 'Required';
  if (digits.length < 3 || digits.length > 4) return '3-4 digits';
  return null;
}

class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = cardDigitsOnly(newValue.text);
    final capped = digits.length > 16 ? digits.substring(0, 16) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < capped.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(capped[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class CardExpiryInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = cardDigitsOnly(newValue.text);
    final capped = digits.length > 4 ? digits.substring(0, 4) : digits;
    final formatted = capped.length <= 2
        ? capped
        : '${capped.substring(0, 2)}/${capped.substring(2)}';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class CardBrandPill extends StatelessWidget {
  const CardBrandPill({super.key, required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final badgeColor = color ?? AppColors.racingOrange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
          color: badgeColor,
        ),
      ),
    );
  }
}

class CardPaymentForm extends StatefulWidget {
  const CardPaymentForm({
    super.key,
    required this.formKey,
    required this.holderController,
    required this.numberController,
    required this.expiryController,
    required this.cvvController,
    this.enabled = true,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController holderController;
  final TextEditingController numberController;
  final TextEditingController expiryController;
  final TextEditingController cvvController;
  final bool enabled;

  @override
  State<CardPaymentForm> createState() => _CardPaymentFormState();
}

class _CardPaymentFormState extends State<CardPaymentForm> {
  bool _obscureCvv = true;

  @override
  void initState() {
    super.initState();
    widget.holderController.addListener(_onCardFieldChanged);
    widget.numberController.addListener(_onCardFieldChanged);
    widget.expiryController.addListener(_onCardFieldChanged);
  }

  @override
  void dispose() {
    widget.holderController.removeListener(_onCardFieldChanged);
    widget.numberController.removeListener(_onCardFieldChanged);
    widget.expiryController.removeListener(_onCardFieldChanged);
    super.dispose();
  }

  void _onCardFieldChanged() {
    if (mounted) setState(() {});
  }

  String _previewNumber() {
    final digits = cardDigitsOnly(widget.numberController.text);
    if (digits.isEmpty) return '••••  ••••  ••••  ••••';
    final padded = digits.padRight(16, '•');
    return '${padded.substring(0, 4)}  ${padded.substring(4, 8)}  '
        '${padded.substring(8, 12)}  ${padded.substring(12, 16)}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brand = detectCardBrand(widget.numberController.text);
    final brandLabel = cardBrandLabel(brand);
    final holderPreview = widget.holderController.text.trim().isEmpty
        ? 'CARDHOLDER NAME'
        : widget.holderController.text.trim().toUpperCase();
    final expiryPreview = widget.expiryController.text.trim().isEmpty
        ? 'MM/YY'
        : widget.expiryController.text.trim();

    return Form(
      key: widget.formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Virtual Card Preview
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: brand == CardBrand.visa
                        ? const [Color(0xFF102A5E), Color(0xFF1D4ED8)]
                        : brand == CardBrand.mastercard
                        ? const [Color(0xFF2B1B17), Color(0xFF7C2D12)]
                        : const [Color(0xFF1A1D24), Color(0xFF2B303B)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Icon(
                          Icons.credit_card_rounded,
                          color: Colors.white70,
                          size: 22,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            brandLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _previewNumber(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            holderPreview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          expiryPreview,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: widget.holderController,
                enabled: widget.enabled,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Cardholder name',
                  prefixIcon: Icon(Icons.person_outline),
                  isDense: true,
                ),
                validator: validateCardHolder,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: widget.numberController,
                enabled: widget.enabled,
                keyboardType: TextInputType.number,
                inputFormatters: [CardNumberInputFormatter()],
                decoration: InputDecoration(
                  labelText: 'Card number',
                  hintText: '4242 4242 4242 4242',
                  prefixIcon: const Icon(Icons.credit_card_outlined),
                  suffixIcon: brand == CardBrand.unknown
                      ? null
                      : Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Center(
                            widthFactor: 1,
                            child: CardBrandPill(label: brandLabel),
                          ),
                        ),
                  isDense: true,
                ),
                validator: validateCardNumber,
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: widget.expiryController,
                      enabled: widget.enabled,
                      keyboardType: TextInputType.number,
                      inputFormatters: [CardExpiryInputFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Expiry (MM/YY)',
                        hintText: '12/28',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                        isDense: true,
                      ),
                      validator: validateCardExpiry,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: widget.cvvController,
                      enabled: widget.enabled,
                      keyboardType: TextInputType.number,
                      obscureText: _obscureCvv,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      decoration: InputDecoration(
                        labelText: 'CVV / CVC',
                        hintText: '123',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _obscureCvv ? 'Show CVV' : 'Hide CVV',
                          icon: Icon(
                            _obscureCvv
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 18,
                          ),
                          onPressed: () =>
                              setState(() => _obscureCvv = !_obscureCvv),
                        ),
                        isDense: true,
                      ),
                      validator: validateCardCvv,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Secured Visa / Mastercard checkout · Card details are not stored.',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows a card authorization dialog and returns a generated payment reference
/// on success, or null if cancelled by the user.
Future<String?> showCardPaymentDialog({
  required BuildContext context,
  required String orderId,
  required String formattedTotal,
  required String cardNumber,
}) async {
  final digits = cardDigitsOnly(cardNumber);
  final last4 = digits.length >= 4
      ? digits.substring(digits.length - 4)
      : digits;
  final brand = cardBrandLabel(detectCardBrand(digits));
  final shortSuffix = (DateTime.now().millisecondsSinceEpoch % 1000000)
      .toString()
      .padLeft(6, '0');
  final paymentRef = '$brand-$last4-$shortSuffix';

  var cancelled = false;
  return showDialog<String?>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return _CardAuthorizationDialog(
        orderId: orderId,
        formattedTotal: formattedTotal,
        brandLabel: brand,
        last4: last4,
        onAuthorized: () {
          if (!cancelled && ctx.mounted) Navigator.pop(ctx, paymentRef);
        },
        onCancel: () {
          cancelled = true;
          if (ctx.mounted) Navigator.pop(ctx, null);
        },
      );
    },
  );
}

class _CardAuthorizationDialog extends StatefulWidget {
  const _CardAuthorizationDialog({
    required this.orderId,
    required this.formattedTotal,
    required this.brandLabel,
    required this.last4,
    required this.onAuthorized,
    required this.onCancel,
  });

  final String orderId;
  final String formattedTotal;
  final String brandLabel;
  final String last4;
  final VoidCallback onAuthorized;
  final VoidCallback onCancel;

  @override
  State<_CardAuthorizationDialog> createState() =>
      _CardAuthorizationDialogState();
}

class _CardAuthorizationDialogState extends State<_CardAuthorizationDialog> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 900), widget.onAuthorized);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MOTOCAR CUSTOM',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            letterSpacing: .7,
                          ),
                        ),
                        Text(
                          '${widget.brandLabel} · CARD PAYMENT',
                          style: const TextStyle(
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
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.credit_card_rounded,
                      color: AppColors.racingOrange,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.brandLabel} •••• ${widget.last4}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            'Order ${widget.orderId}',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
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
                '\$${widget.formattedTotal} USD',
                style: const TextStyle(
                  color: AppColors.racingOrange,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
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
                        'Authorizing card payment…',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: widget.onCancel,
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
