import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/motocar_api.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';

Future<void> showOrderDetailSheet(
  BuildContext context,
  Map<String, dynamic> order,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => OrderDetailSheet(initialOrder: order),
  );
}

class OrderDetailSheet extends ConsumerStatefulWidget {
  const OrderDetailSheet({super.key, required this.initialOrder});

  final Map<String, dynamic> initialOrder;

  @override
  ConsumerState<OrderDetailSheet> createState() => _OrderDetailSheetState();
}

class _OrderDetailSheetState extends ConsumerState<OrderDetailSheet> {
  late Map<String, dynamic> _order;
  List<Map<String, dynamic>> _items = const [];
  List<Map<String, dynamic>> _steps = const [];
  Map<String, dynamic>? _courier;
  bool _isLoading = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _order = Map<String, dynamic>.from(widget.initialOrder);
    _items = _mapList(widget.initialOrder['items']);
    _steps = _mapList(widget.initialOrder['steps']);
    final initialCourier = widget.initialOrder['courier'];
    if (initialCourier is Map<String, dynamic>) {
      _courier = initialCourier;
    }
    _fetchDetails();
  }

  String? get _orderNumber => _firstText(_order, const [
    'order_number',
    'order_code',
    'id',
  ]);

  Future<void> _fetchDetails() async {
    final orderNumber = _orderNumber;
    if (orderNumber == null || orderNumber.isEmpty) return;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final response = await ref
          .read(motocarApiProvider)
          .trackOrder(orderNumber);
      if (!mounted) return;
      final data = response['data'];
      final dataMap = data is Map<String, dynamic> ? data : response;
      final fetchedOrder = dataMap['order'] is Map<String, dynamic>
          ? dataMap['order'] as Map<String, dynamic>
          : dataMap;
      final fetchedItems = _mapList(
        dataMap['items'] ?? fetchedOrder['items'],
      );
      final fetchedSteps = _mapList(
        dataMap['steps'] ?? fetchedOrder['steps'],
      );
      final fetchedCourier = dataMap['courier'] is Map<String, dynamic>
          ? dataMap['courier'] as Map<String, dynamic>
          : null;

      setState(() {
        _order = {..._order, ...fetchedOrder};
        if (fetchedItems.isNotEmpty) _items = fetchedItems;
        if (fetchedSteps.isNotEmpty) _steps = fetchedSteps;
        if (fetchedCourier != null) _courier = fetchedCourier;
      });
    } catch (error) {
      if (mounted) setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final orderNumber = _orderNumber ?? 'Order';
    final status =
        _firstText(_order, const ['status', 'order_status']) ?? 'confirmed';
    final createdAt = _firstText(_order, const ['created_at', 'order_date']);
    final orderType = _firstText(_order, const ['order_type'])?.toUpperCase();
    final paymentMethod =
        _firstText(_order, const ['payment_method'])?.toUpperCase() ?? 'KHQR';
    final paymentStatus =
        _firstText(_order, const ['payment_status']) ?? 'paid';
    final paymentRef = _firstText(_order, const ['payment_reference']);
    final courierName =
        _firstText(_order, const ['courier_name', 'delivery_partner']) ??
        _firstText(_courier, const ['name']);
    final trackingNumber =
        _firstText(_order, const ['tracking_number']) ??
        _firstText(_courier, const ['tracking_code']);
    final customerName = _firstText(_order, const [
      'customer_name',
      'recipient_name',
    ]);
    final customerPhone = _firstText(_order, const [
      'customer_phone',
      'delivery_phone',
      'phone',
    ]);
    final shippingAddress = _firstText(_order, const ['shipping_address']);
    final notes = _firstText(_order, const ['notes']);

    final totalAmount = _formatCurrency(
      _firstText(_order, const ['total_amount', 'total']),
    );
    final subtotal = _formatCurrency(_firstText(_order, const ['subtotal']));
    final shippingFee = _formatCurrency(
      _firstText(_order, const ['shipping_fee', 'delivery_fee']),
    );
    final discountAmount = _parseNumber(
      _firstText(_order, const ['discount_amount']),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              orderNumber,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusChip(status: status),
                        ],
                      ),
                      if (createdAt != null || orderType != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          [
                            ?createdAt,
                            ?orderType,
                          ].join(' · '),
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          if (_isLoading)
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.racingOrange,
            ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionTitle('Items (${_items.length})'),
                  const SizedBox(height: 8),
                  if (_items.isEmpty)
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _isLoading
                                    ? 'Loading order items…'
                                    : 'Item details unavailable.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (_loadError != null && !_isLoading)
                              TextButton(
                                onPressed: _fetchDetails,
                                child: Text(l10n?.retry ?? 'Retry'),
                              ),
                          ],
                        ),
                      ),
                    )
                  else
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: List.generate(_items.length, (index) {
                            final item = _items[index];
                            final name =
                                _firstText(item, const [
                                  'product_name',
                                  'name',
                                  'title',
                                ]) ??
                                'Part';
                            final sku = _firstText(item, const [
                              'product_sku',
                              'sku',
                            ]);
                            final qty =
                                _firstText(item, const ['quantity', 'qty']) ??
                                '1';
                            final unitPrice = _formatCurrency(
                              _firstText(item, const ['unit_price', 'price']),
                            );
                            final lineTotal =
                                _formatCurrency(
                                  _firstText(item, const ['total_price']),
                                ) ??
                                unitPrice;
                            final imageUrl = _firstText(item, const [
                              'product_image',
                              'thumbnail',
                              'image_url',
                            ]);
                            return Column(
                              children: [
                                if (index > 0)
                                  Divider(
                                    height: 16,
                                    color: colorScheme.outlineVariant,
                                  ),
                                Row(
                                  children: [
                                    _OrderItemThumb(imageUrl: imageUrl),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            [
                                              ?sku,
                                              'Qty: $qty',
                                              ?unitPrice,
                                            ].join(' · '),
                                            style: TextStyle(
                                              fontSize: 11,
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (lineTotal != null)
                                      Padding(
                                        padding: const EdgeInsets.only(left: 8),
                                        child: Text(
                                          lineTotal,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.racingOrange,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  const _SectionTitle('Payment & Summary'),
                  const SizedBox(height: 8),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          _DetailRow(
                            'Payment Method',
                            '$paymentMethod · ${paymentStatus.toUpperCase()}',
                          ),
                          if (paymentRef != null)
                            _DetailRow('Payment Ref', paymentRef),
                          if (subtotal != null)
                            _DetailRow('Subtotal', subtotal),
                          if (shippingFee != null)
                            _DetailRow('Delivery Fee', shippingFee),
                          if (discountAmount != null && discountAmount > 0)
                            _DetailRow(
                              'Discount',
                              '-\$${discountAmount.toStringAsFixed(2)}',
                            ),
                          if (totalAmount != null) ...[
                            Divider(
                              height: 16,
                              color: colorScheme.outlineVariant,
                            ),
                            _DetailRow(
                              'Total Amount',
                              '$totalAmount USD',
                              highlight: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (courierName != null ||
                      trackingNumber != null ||
                      customerName != null ||
                      customerPhone != null ||
                      shippingAddress != null ||
                      notes != null) ...[
                    const SizedBox(height: 14),
                    const _SectionTitle('Delivery & Logistics'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            if (customerName != null)
                              _DetailRow('Recipient', customerName),
                            if (customerPhone != null)
                              _DetailRow('Phone', customerPhone),
                            if (courierName != null)
                              _DetailRow('Courier', courierName),
                            if (trackingNumber != null)
                              _DetailRow('Tracking #', trackingNumber),
                            if (shippingAddress != null)
                              _DetailRow('Address', shippingAddress),
                            if (notes != null) _DetailRow('Notes', notes),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_steps.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const _SectionTitle('Order Progress'),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: _steps.map((step) {
                            final done = step['done'] == true;
                            final active = step['active'] == true;
                            final title =
                                _firstText(step, const ['title']) ?? 'Step';
                            final time = _firstText(step, const ['time']);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Icon(
                                    done
                                        ? Icons.check_circle
                                        : active
                                        ? Icons.timelapse
                                        : Icons.radio_button_unchecked,
                                    size: 18,
                                    color: done
                                        ? Colors.green
                                        : active
                                        ? AppColors.racingOrange
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: done || active
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  if (time != null)
                                    Text(
                                      time,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_orderNumber != null && _orderNumber!.startsWith('MCC-'))
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  context.go(AppRoutes.trackOrderPath(_orderNumber!));
                },
                icon: const Icon(Icons.local_shipping_outlined),
                label: Text(l10n?.trackShipment ?? 'Track Shipment'),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final lower = status.toLowerCase();
    final Color color =
        lower.contains('deliver') ||
            lower.contains('complete') ||
            lower.contains('confirm')
        ? Colors.green
        : lower.contains('cancel')
        ? Theme.of(context).colorScheme.error
        : AppColors.racingOrange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _OrderItemThumb extends StatelessWidget {
  const _OrderItemThumb({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.surfaceContainerHighest;
    if (imageUrl == null || imageUrl!.isEmpty) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.inventory_2_outlined, size: 22),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        placeholder: (_, _) => Container(width: 48, height: 48, color: bg),
        errorWidget: (_, _, _) => Container(
          width: 48,
          height: 48,
          color: bg,
          child: const Icon(Icons.inventory_2_outlined, size: 22),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: highlight ? 14 : 12.5,
                fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                color: highlight ? AppColors.racingOrange : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

List<Map<String, dynamic>> _mapList(dynamic raw) {
  if (raw is! List) return const [];
  return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}

String? _firstText(Map<String, dynamic>? map, List<String> keys) {
  if (map == null) return null;
  for (final key in keys) {
    final val = map[key];
    if (val != null && val.toString().trim().isNotEmpty) {
      return val.toString().trim();
    }
  }
  return null;
}

double? _parseNumber(String? raw) {
  if (raw == null) return null;
  return double.tryParse(raw.replaceAll(RegExp(r'[^0-9.-]'), ''));
}

String? _formatCurrency(String? raw) {
  if (raw == null) return null;
  final number = double.tryParse(raw);
  if (number != null) return '\$${number.toStringAsFixed(2)}';
  return raw.startsWith('\$') ? raw : '\$$raw';
}
