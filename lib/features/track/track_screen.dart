import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/motocar_api.dart';

class _OrderStatus {
  final String trackingId;
  final String status;
  final String estimatedDelivery;
  final List<String> milestones;
  final int completedSteps;

  const _OrderStatus({
    required this.trackingId,
    required this.status,
    required this.estimatedDelivery,
    required this.milestones,
    required this.completedSteps,
  });
}

class TrackOrderScreen extends ConsumerStatefulWidget {
  final String? initialOrderNumber;

  const TrackOrderScreen({super.key, this.initialOrderNumber});

  @override
  ConsumerState<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends ConsumerState<TrackOrderScreen> {
  final _trackingController = TextEditingController();
  _OrderStatus? _result;
  String? _error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialOrder(widget.initialOrderNumber);
  }

  @override
  void didUpdateWidget(covariant TrackOrderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialOrderNumber != widget.initialOrderNumber) {
      _loadInitialOrder(widget.initialOrderNumber);
    }
  }

  void _loadInitialOrder(String? orderNumber) {
    final value = orderNumber?.trim();
    if (value == null || value.isEmpty) return;
    _trackingController.text = value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _lookupOrder();
    });
  }

  static const _defaultMilestones = [
    'Order Confirmed & Fitment Verified',
    'Dispatched from Regional Hub',
    'Customs Clearance (Phnom Penh)',
    'Delivered / Workshop Installation',
  ];

  @override
  void dispose() {
    _trackingController.dispose();
    super.dispose();
  }

  Future<void> _lookupOrder() async {
    final code = _trackingController.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() {
        _result = null;
        _error = 'Enter your order number (e.g. MCC-2026-10482)';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ref.read(motocarApiProvider).trackOrder(code);
      if (!mounted) return;
      final data = response['data'];
      final dataMap = data is Map<String, dynamic> ? data : response;
      final order = dataMap['order'] is Map<String, dynamic>
          ? dataMap['order'] as Map<String, dynamic>
          : dataMap;

      final statusText =
          (order['status'] ?? order['order_status'] ?? 'Processing')
              .toString();
      final eta =
          (order['estimated_delivery'] ??
                  order['eta'] ??
                  dataMap['estimated_delivery'] ??
                  'Est. Arrival: 2–3 Business Days')
              .toString();

      final rawSteps = dataMap['steps'];
      final rawMilestones = order['milestones'] ?? dataMap['milestones'];
      final List<String> milestones;
      int? doneStepsCount;
      if (rawSteps is List && rawSteps.isNotEmpty) {
        final stepMaps = rawSteps.whereType<Map>().toList(growable: false);
        if (stepMaps.isNotEmpty) {
          milestones = stepMaps
              .map(
                (step) => (step['title'] ?? step['desc'] ?? '').toString(),
              )
              .where((title) => title.isNotEmpty)
              .toList(growable: false);
          doneStepsCount = stepMaps
              .where((step) => step['done'] == true)
              .length;
        } else {
          milestones = _defaultMilestones;
        }
      } else if (rawMilestones is List && rawMilestones.isNotEmpty) {
        milestones = rawMilestones
            .map((e) => e.toString())
            .toList(growable: false);
      } else {
        milestones = _defaultMilestones;
      }

      final completedSteps =
          doneStepsCount ??
          _resolveCompletedSteps(
            statusText,
            order['completed_steps'],
            milestones.length,
          );

      setState(() {
        _result = _OrderStatus(
          trackingId:
              (order['order_number'] ?? order['tracking_id'] ?? code)
                  .toString(),
          status: statusText,
          estimatedDelivery: eta,
          milestones: milestones,
          completedSteps: completedSteps,
        );
      });
    } catch (error) {
      if (!mounted) return;
      if (error is MotocarApiException &&
          error.statusCode != null &&
          error.statusCode! >= 500) {
        try {
          final orders = await ref
              .read(motocarApiProvider)
              .fetchAccountOrders();
          Map<String, dynamic>? matchingOrder;
          for (final order in orders) {
            final orderNumber =
                order['order_number'] ?? order['order_code'] ?? order['id'];
            if (orderNumber?.toString().trim().toUpperCase() == code) {
              matchingOrder = order;
              break;
            }
          }

          if (matchingOrder != null && mounted) {
            final status =
                (matchingOrder['status'] ??
                        matchingOrder['order_status'] ??
                        'Order placed')
                    .toString();
            setState(() {
              _error = null;
              _result = _OrderStatus(
                trackingId: code,
                status: status,
                estimatedDelivery: 'Live tracking unavailable',
                milestones: const [
                  'Order found in your account history',
                  'Shipment tracking details are temporarily unavailable',
                ],
                completedSteps: 1,
              );
            });
            return;
          }
        } catch (_) {
          // Preserve the tracking error if account history cannot be loaded.
        }
      }
      setState(() {
        _result = null;
        _error = error.toString();
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int _resolveCompletedSteps(String status, dynamic rawSteps, int maxSteps) {
    if (rawSteps is num) {
      return rawSteps.toInt().clamp(0, maxSteps);
    }
    final normalized = status.toLowerCase();
    if (normalized.contains('deliver') || normalized.contains('complete')) {
      return maxSteps;
    }
    if (normalized.contains('custom') || normalized.contains('ready')) {
      return maxSteps >= 3 ? 3 : maxSteps;
    }
    if (normalized.contains('ship') ||
        normalized.contains('transit') ||
        normalized.contains('dispatch')) {
      return maxSteps >= 2 ? 2 : maxSteps;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'TRACK YOUR ORDER',
            style: TextStyle(
              color: Colors.deepOrange,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Real-Time Freight & Workshop Status',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _trackingController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: 'Order or Air-Freight ID',
              hintText: 'MCC-2026-XXXXX or APX-XXXXXX',
              errorText: _error,
              filled: true,
              fillColor: colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onSubmitted: (_) => _lookupOrder(),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _lookupOrder,
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search),
            label: Text(_isLoading ? 'Tracking...' : 'Track Shipment'),
          ),
          const SizedBox(height: 24),
          if (_result != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _result!.trackingId,
                          style: const TextStyle(
                            color: Colors.cyan,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _result!.estimatedDelivery,
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _result!.status,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Divider(height: 24),
                    ...List.generate(_result!.milestones.length, (i) {
                      final done = i < _result!.completedSteps;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Icon(
                              done
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              size: 20,
                              color: done ? Colors.green : Colors.grey,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _result!.milestones[i],
                                style: TextStyle(
                                  fontWeight: done
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: done ? null : Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
