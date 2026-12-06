import 'package:flutter/material.dart';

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

class TrackOrderScreen extends StatefulWidget {
  const TrackOrderScreen({super.key});

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  final _trackingController = TextEditingController();
  _OrderStatus? _result;
  String? _error;

  static final _trackingRegex = RegExp(
    r'^(MCC-2026-\d{5}|APX-[A-Z0-9]{6})$',
    caseSensitive: false,
  );

  @override
  void dispose() {
    _trackingController.dispose();
    super.dispose();
  }

  void _lookupOrder() {
    final code = _trackingController.text.trim().toUpperCase();
    if (!_trackingRegex.hasMatch(code)) {
      setState(() {
        _result = null;
        _error = 'Enter a valid code (e.g. MCC-2026-10482 or APX-94821A)';
      });
      return;
    }

    // Replace with live API lookup
    setState(() {
      _error = null;
      _result = _OrderStatus(
        trackingId: code,
        status: code.startsWith('APX')
            ? 'Ready at Phnom Penh Partner Garage'
            : 'In Air-Freight Transit (BKK → PNH)',
        estimatedDelivery: 'Est. Arrival: 2–3 Business Days',
        milestones: const [
          'Order Confirmed & Fitment Verified',
          'Dispatched from Regional Hub',
          'Customs Clearance (Phnom Penh)',
          'Delivered / Workshop Installation',
        ],
        completedSteps: code.startsWith('APX') ? 4 : 2,
      );
    });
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
            onPressed: _lookupOrder,
            icon: const Icon(Icons.search),
            label: const Text('Track Shipment'),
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
