import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_state.dart';

class PartnerGarage {
  final String id;
  final String name;
  final String district;
  final String focus; // 'Motorcycle', 'Car / 4x4', or 'Both'
  final double rating;
  final int reviewCount;
  final List<String> specialties;
  final bool isCertified;

  const PartnerGarage({
    required this.id,
    required this.name,
    required this.district,
    required this.focus,
    required this.rating,
    required this.reviewCount,
    required this.specialties,
    this.isCertified = true,
  });
}

class GaragesScreen extends ConsumerStatefulWidget {
  const GaragesScreen({super.key});

  @override
  ConsumerState<GaragesScreen> createState() => _GaragesScreenState();
}

class _GaragesScreenState extends ConsumerState<GaragesScreen> {
  String _selectedFocus = 'All';

  static const _filters = ['All', 'Motorcycle', 'Car / 4x4'];

  static const _garages = <PartnerGarage>[
    PartnerGarage(
      id: 'g1',
      name: 'Apex Speed Garage Phnom Penh',
      district: 'Tuol Kork, Phnom Penh',
      focus: 'Motorcycle',
      rating: 4.9,
      reviewCount: 128,
      specialties: ['Exhaust Fitting', 'ECU Remapping', 'Track Prep'],
    ),
    PartnerGarage(
      id: 'g2',
      name: 'R-Performance 4x4 Workshop',
      district: 'Sen Sok, Phnom Penh',
      focus: 'Car / 4x4',
      rating: 4.8,
      reviewCount: 94,
      specialties: [
        'Coilover Lift Kits',
        'Beadlock Mounting',
        'Brake Upgrades',
      ],
    ),
    PartnerGarage(
      id: 'g3',
      name: 'MotoCustom Studio Cambodia',
      district: 'Chamkar Mon, Phnom Penh',
      focus: 'Both',
      rating: 4.9,
      reviewCount: 76,
      specialties: ['Carbon Aero Fitment', 'Dyno Tuning', 'Custom Wiring'],
    ),
  ];

  List<PartnerGarage> get _filteredGarages {
    if (_selectedFocus == 'All') return _garages;
    return _garages
        .where((g) => g.focus == _selectedFocus || g.focus == 'Both')
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final garages = _filteredGarages;
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.certifiedInstallers,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.partnerGaragesPhnomPenh,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((f) {
                    final selected = _selectedFocus == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          _garageFocusLabel(l10n, f),
                          style: TextStyle(
                            color: selected
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: selected,
                        showCheckmark: true,
                        checkmarkColor: colorScheme.onPrimary,
                        selectedColor: colorScheme.primary,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        side: BorderSide(
                          color: selected
                              ? colorScheme.primary
                              : colorScheme.outlineVariant,
                        ),
                        onSelected: (_) => setState(() => _selectedFocus = f),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: garages.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final garage = garages[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              garage.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (garage.isCertified)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).primaryColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              child: Text(
                                l10n.certified,
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            garage.district,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                          const Spacer(),
                          Icon(Icons.star, size: 15, color: Colors.amber),
                          const SizedBox(width: 3),
                          Text(
                            '${garage.rating} (${garage.reviewCount})',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: garage.specialties
                            .map(
                              (s) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: colorScheme.outlineVariant,
                                  ),
                                ),
                                child: Text(
                                  _garageSpecialtyLabel(l10n, s),
                                  style: TextStyle(
                                    color: colorScheme.onSurfaceVariant,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                          ),
                          onPressed: () => _openBookingSheet(context, garage),
                          icon: const Icon(Icons.calendar_month_outlined),
                          label: Text(
                            l10n.bookInstallationBay,
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openBookingSheet(BuildContext context, PartnerGarage garage) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final vehicles = ref.read(savedVehiclesProvider);
    final activeVehicle = ref.read(selectedVehicleProvider);

    GarageVehicle? chosenVehicle =
        activeVehicle ?? (vehicles.isNotEmpty ? vehicles.first : null);
    String selectedService = 'Certified Part Installation (+\$25)';
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    String selectedSlot = '10:00 AM';
    final notesController = TextEditingController();

    const services = [
      'Certified Part Installation (+\$25)',
      'Dyno & ECU Calibration',
      'Suspension & Alignment Setup',
    ];
    const slots = ['09:00 AM', '10:00 AM', '01:30 PM', '04:00 PM'];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.bookAtGarage(garage.name),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    garage.district,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // Vehicle Picker
                  DropdownButtonFormField<GarageVehicle>(
                    value: chosenVehicle,
                    decoration: InputDecoration(
                      labelText: l10n.vehicle,
                      border: OutlineInputBorder(),
                    ),
                    items: vehicles
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text(
                              v.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setSheetState(() => chosenVehicle = v),
                  ),
                  const SizedBox(height: 12),

                  // Service Selector
                  DropdownButtonFormField<String>(
                    value: selectedService,
                    decoration: InputDecoration(
                      labelText: l10n.serviceType,
                      border: OutlineInputBorder(),
                    ),
                    items: services
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(_garageServiceLabel(l10n, s)),
                          ),
                        )
                        .toList(),
                    onChanged: (s) {
                      if (s != null) setSheetState(() => selectedService = s);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Date Picker Row
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 60)),
                      );
                      if (picked != null) {
                        setSheetState(() => selectedDate = picked);
                      }
                    },
                    icon: const Icon(Icons.event),
                    label: Text(
                      '${l10n.date}: ${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Time Slot Chips
                  Text(
                    l10n.preferredBaySlot,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: slots.map((slot) {
                      final active = selectedSlot == slot;
                      return ChoiceChip(
                        label: Text(slot),
                        selected: active,
                        selectedColor: colorScheme.primary.withValues(
                          alpha: 0.16,
                        ),
                        onSelected: (_) =>
                            setSheetState(() => selectedSlot = slot),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: notesController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.orderFitmentNotes,
                      hintText: l10n.fitmentNotesHint,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.bookingConfirmed(
                              garage.name,
                              selectedSlot,
                              chosenVehicle?.name ?? l10n.vehicle,
                            ),
                          ),
                        ),
                      );
                    },
                    child: Text(l10n.confirmWorkshopBooking),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).whenComplete(notesController.dispose);
  }
}

String _garageFocusLabel(AppLocalizations l10n, String focus) {
  return switch (focus) {
    'All' => l10n.allVehicles,
    'Motorcycle' => l10n.motorcycle,
    'Car / 4x4' => l10n.car4x4,
    _ => focus,
  };
}

String _garageServiceLabel(AppLocalizations l10n, String service) {
  return switch (service) {
    'Certified Part Installation (+\$25)' => l10n.certifiedInstallation,
    'Dyno & ECU Calibration' => l10n.dynoEcuCalibration,
    'Suspension & Alignment Setup' => l10n.suspensionAlignment,
    _ => service,
  };
}

String _garageSpecialtyLabel(AppLocalizations l10n, String specialty) {
  return switch (specialty) {
    'Exhaust Fitting' => l10n.exhaustFitting,
    'ECU Remapping' => l10n.ecuRemapping,
    'Track Prep' => l10n.trackPrep,
    'Coilover Lift Kits' => l10n.coiloverLiftKits,
    'Beadlock Mounting' => l10n.beadlockMounting,
    'Brake Upgrades' => l10n.brakeUpgrades,
    'Carbon Aero Fitment' => l10n.carbonAeroFitment,
    'Dyno Tuning' => l10n.dynoTuning,
    'Custom Wiring' => l10n.customWiring,
    _ => specialty,
  };
}
