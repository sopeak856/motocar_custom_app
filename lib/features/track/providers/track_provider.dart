import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/track_order.dart';

final activeOrdersTrackingProvider = Provider<List<TrackOrder>>((ref) {
  return const [
    TrackOrder(
      orderId: 'MTC-99214',
      trackingCode: 'TRACK-KH-882190',
      vehicleName: '2023 Toyota Supra 3.0',
      partName: 'HKS Super Turbo Dual Exhaust System',
      assignedGarage: 'Apex Precision Performance',
      garageAddress: 'No. 42B Street 598, Toul Kork, Phnom Penh',
      garagePhone: '+855 23 881 992',
      technicianName: 'Master Tech Vichet S. (ASE & HKS Certified)',
      carrier: 'DHL Global Forwarding Aviation',
      airWaybill: 'AWB-8839201-KHM',
      estimatedDelivery: 'Tomorrow, Bay 2 Reserved',
      hasInstallation: true,
      status: TrackingStatus.atPartnerGarage,
      steps: [
        TrackingStep(
          title: 'Order Confirmed & Fitment Verified',
          description:
              'Fitment CAD matched to Toyota Supra 3.0 B58 engine bay. Payment verified.',
          time: 'Nov 20, 10:30 AM',
          isCompleted: true,
        ),
        TrackingStep(
          title: 'Air-Freight Dispatched from Yokohama',
          description:
              'Shipped via DHL Aviation from Tokyo Narita hub with priority handling.',
          time: 'Nov 22, 02:15 PM',
          isCompleted: true,
        ),
        TrackingStep(
          title: 'Customs Clearance at Phnom Penh Airport',
          description:
              'Import tax declaration processed and cleared without customer delay.',
          time: 'Nov 23, 05:40 PM',
          isCompleted: true,
        ),
        TrackingStep(
          title: 'Received at Apex Precision Garage',
          description:
              'Part inspected in Bay 2. Hardware and gaskets confirmed 100% complete.',
          time: 'Nov 24, 09:00 AM',
          isCompleted: true,
          isCurrent: true,
        ),
        TrackingStep(
          title: 'Professional Installation & Dyno Check',
          description:
              'Vehicle drop-off scheduled for Nov 25, 10:00 AM. Dyno run included.',
          time: 'Estimated Nov 25',
          isCompleted: false,
        ),
      ],
    ),
    TrackOrder(
      orderId: 'MTC-88102',
      trackingCode: 'TRACK-KH-904128',
      vehicleName: 'Honda CB650R Neo Sports (2023)',
      partName: 'Akrapovic Racing Line Titanium Full Exhaust',
      assignedGarage: 'Phnom Penh Precision Tuning',
      garageAddress: 'Street 2004, Sen Sok, Phnom Penh',
      garagePhone: '+855 12 345 678',
      technicianName: 'Sokha Meng (Motorcycle Specialist)',
      carrier: 'Air Cargo Express Europe',
      airWaybill: 'AWB-4410294-SLO',
      estimatedDelivery: 'Nov 27, 2026',
      hasInstallation: true,
      status: TrackingStatus.inTransit,
      steps: [
        TrackingStep(
          title: 'Order Confirmed & Factory Allocation',
          description:
              'Allocated from Akrapovic central manufacturing facility in Slovenia.',
          time: 'Nov 23, 08:00 AM',
          isCompleted: true,
        ),
        TrackingStep(
          title: 'In International Transit',
          description:
              'Ljubljana -> Doha Cargo Transit -> En route to Phnom Penh (PNH).',
          time: 'Nov 25, 04:30 PM',
          isCompleted: true,
          isCurrent: true,
        ),
        TrackingStep(
          title: 'Customs Clearance & Garage Delivery',
          description: 'Scheduled arrival at Sen Sok Partner Garage Bay 1.',
          time: 'Nov 27, 11:00 AM',
          isCompleted: false,
        ),
        TrackingStep(
          title: 'Torque Check & Exhaust Sound Calibration',
          description: 'Acoustic baffle and lambda sensor setup.',
          time: 'Pending Delivery',
          isCompleted: false,
        ),
      ],
    ),
    TrackOrder(
      orderId: 'MTC-77409',
      trackingCode: 'TRACK-KH-771920',
      vehicleName: 'Ford Ranger Raptor 3.0 V6 (2024)',
      partName: 'Method 701 Trail Series Matte Black Wheels 17x8.5',
      assignedGarage: 'Angkor 4x4 Off-Road Custom Center',
      garageAddress: 'National Highway 6, Siem Reap / Phnom Penh Hub',
      garagePhone: '+855 98 765 432',
      technicianName: 'Chann Vathana (Off-Road Lead)',
      carrier: 'Ocean Cargo & Air Logistics',
      airWaybill: 'AWB-1992013-USA',
      estimatedDelivery: 'Ready for Pickup',
      hasInstallation: true,
      status: TrackingStatus.installedAndReady,
      steps: [
        TrackingStep(
          title: 'Order Confirmed',
          description: 'Bead Grip technology specifications validated.',
          time: 'Nov 15, 09:00 AM',
          isCompleted: true,
        ),
        TrackingStep(
          title: 'Delivered to Partner Garage',
          description: 'Mounted and road-force balanced with 35-inch AT tires.',
          time: 'Nov 19, 02:00 PM',
          isCompleted: true,
        ),
        TrackingStep(
          title: 'Installed & Quality Tested',
          description:
              'All lug nuts torqued to 135 Nm. Test driven and ready for collection!',
          time: 'Nov 21, 04:30 PM',
          isCompleted: true,
          isCurrent: true,
        ),
      ],
    ),
  ];
});

final selectedTrackOrderIdProvider = StateProvider<String>((ref) => 'MTC-99214');

final selectedTrackOrderProvider = Provider<TrackOrder?>((ref) {
  final orders = ref.watch(activeOrdersTrackingProvider);
  final selectedId = ref.watch(selectedTrackOrderIdProvider);
  try {
    return orders.firstWhere((o) => o.orderId == selectedId);
  } catch (_) {
    return orders.isNotEmpty ? orders.first : null;
  }
});
