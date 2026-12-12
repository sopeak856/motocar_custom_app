import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motocar_custom_app/core/l10n/app_localizations.dart';
import 'package:motocar_custom_app/core/router/app_routes.dart';
import 'package:motocar_custom_app/core/theme/app_colors.dart';
import 'package:motocar_custom_app/features/garage_fitment/models/garage_vehicle.dart';
import 'package:motocar_custom_app/features/garage_fitment/providers/garage_fitment_provider.dart';
import 'package:motocar_custom_app/features/shop/providers/shop_provider.dart';

enum VehicleSegment { all, motorcycle, car, truck4x4 }

class HeroVehicleFitmentCard extends ConsumerStatefulWidget {
  const HeroVehicleFitmentCard({super.key});

  @override
  ConsumerState<HeroVehicleFitmentCard> createState() =>
      _HeroVehicleFitmentCardState();
}

class _HeroVehicleFitmentCardState
    extends ConsumerState<HeroVehicleFitmentCard> {
  VehicleSegment _selectedSegment = VehicleSegment.all;
  String _selectedMake = '';
  String _selectedYear = '2024';
  late final TextEditingController _modelController;

  final List<String> _years = ['2024', '2023', '2022', '2021', '2020', '2019'];

  List<String> get _makesForSegment {
    switch (_selectedSegment) {
      case VehicleSegment.motorcycle:
        return ['Honda', 'Yamaha', 'Kawasaki', 'Ducati', 'BMW Motorrad', 'KTM'];
      case VehicleSegment.car:
        return ['Toyota', 'Honda', 'Nissan', 'BMW', 'Porsche', 'Subaru'];
      case VehicleSegment.truck4x4:
        return ['Ford', 'Toyota', 'Jeep', 'Isuzu', 'Mitsubishi'];
      case VehicleSegment.all:
        return [
          'Honda',
          'Ford',
          'Toyota',
          'BMW',
          'Nissan',
          'Kawasaki',
          'Porsche',
        ];
    }
  }

  @override
  void initState() {
    super.initState();
    _modelController = TextEditingController(text: 'CB650R');
  }

  @override
  void dispose() {
    _modelController.dispose();
    super.dispose();
  }

  void _onFindParts() {
    final make = _selectedMake.isEmpty ? 'Honda' : _selectedMake;
    final model = _modelController.text.trim().isEmpty
        ? 'CB650R'
        : _modelController.text.trim();
    final year = int.tryParse(_selectedYear) ?? 2024;

    VehicleCategory cat = VehicleCategory.car;
    if (_selectedSegment == VehicleSegment.motorcycle) {
      cat = VehicleCategory.motorcycle;
    } else if (_selectedSegment == VehicleSegment.truck4x4) {
      cat = VehicleCategory.truck;
    }

    // Register vehicle or set active fitment
    final newVehicle = GarageVehicle(
      id: 'veh_${DateTime.now().millisecondsSinceEpoch}',
      make: make,
      model: model,
      year: year,
      trim: 'Custom Fitment',
      engine: 'Performance Spec',
      category: cat,
      isPrimary: true,
    );

    ref.read(garageVehiclesProvider.notifier).addVehicle(newVehicle);
    ref.read(searchQueryProvider.notifier).state = model;
    ref.read(fitmentOnlyFilterProvider.notifier).state = true;

    context.go(AppRoutes.shop);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return Stack(
      children: [
        // Full-bleed Hero Visual with Gradient Overlay
        SizedBox(
          height: 480,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=1200&q=80',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: AppColors.background),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.6),
                      isDark
                          ? AppColors.background.withValues(alpha: 0.95)
                          : AppColors.backgroundLight.withValues(alpha: 0.95),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Hero Content & Fitment Card
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.racingOrange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.racingOrange, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt, size: 14, color: AppColors.racingOrange),
                    SizedBox(width: 4),
                    Text(
                      l10n.fitmentBadge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: AppColors.racingOrange,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Title
              Text(
                l10n.heroHeadline,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.heroDescription,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),

              // Embedded Vehicle Fitment Card
              Card(
                elevation: 4,
                shadowColor: Colors.black.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: theme.dividerColor, width: 1.2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Segmented Control (All Vehicles / Motorcycle / Car / 4x4)
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceElevated
                              : AppColors.surfaceElevatedLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: theme.dividerColor),
                        ),
                        child: Row(
                          children: [
                            _buildSegmentItem(
                              label: l10n.allVehicles,
                              icon: Icons.grid_view_rounded,
                              segment: VehicleSegment.all,
                              isDark: isDark,
                            ),
                            _buildSegmentItem(
                              label: l10n.bikes,
                              icon: Icons.two_wheeler_rounded,
                              segment: VehicleSegment.motorcycle,
                              isDark: isDark,
                            ),
                            _buildSegmentItem(
                              label: l10n.cars,
                              icon: Icons.directions_car_rounded,
                              segment: VehicleSegment.car,
                              isDark: isDark,
                            ),
                            _buildSegmentItem(
                              label: l10n.fourByFour,
                              icon: Icons.terrain_rounded,
                              segment: VehicleSegment.truck4x4,
                              isDark: isDark,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Row 1: Make Dropdown & Year Dropdown
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              menuMaxHeight: MediaQuery.sizeOf(context).height * 0.45,
                              borderRadius: BorderRadius.circular(12),
                              initialValue:
                                  _makesForSegment.contains(_selectedMake)
                                  ? _selectedMake
                                  : '',
                              decoration: InputDecoration(
                                labelText: l10n.make,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: '',
                                  child: Text(
                                    l10n.allMakes,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                ..._makesForSegment.map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(
                                      m,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedMake = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              menuMaxHeight: MediaQuery.sizeOf(context).height * 0.45,
                              borderRadius: BorderRadius.circular(12),
                              initialValue: _selectedYear,
                              decoration: InputDecoration(
                                labelText: l10n.year,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                              items: _years
                                  .map(
                                    (y) => DropdownMenuItem(
                                      value: y,
                                      child: Text(
                                        y,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedYear = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Row 2: Model Input
                      TextField(
                        controller: _modelController,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          labelText: l10n.modelTrim,
                          hintText: l10n.modelExample,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          prefixIcon: Icon(
                            Icons.drive_file_rename_outline,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Orange Find Compatible Parts CTA
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.search, size: 20),
                          label: Text(
                            l10n.findCompatibleParts,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.racingOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _onFindParts,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentItem({
    required String label,
    required IconData icon,
    required VehicleSegment segment,
    required bool isDark,
  }) {
    final isSelected = _selectedSegment == segment;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedSegment = segment;
            if (!_makesForSegment.contains(_selectedMake)) {
              _selectedMake = '';
            }
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.racingOrange : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? Colors.white : AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? Colors.white
                      : (isDark
                            ? AppColors.textSecondary
                            : AppColors.textSecondaryLight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
