enum TrackingStatus {
  ordered,
  allocated,
  inTransit,
  atPartnerGarage,
  installedAndReady,
}

class TrackingStep {
  final String title;
  final String description;
  final String time;
  final bool isCompleted;
  final bool isCurrent;

  const TrackingStep({
    required this.title,
    required this.description,
    required this.time,
    this.isCompleted = false,
    this.isCurrent = false,
  });
}

class TrackOrder {
  final String orderId;
  final String trackingCode;
  final String vehicleName;
  final String partName;
  final String assignedGarage;
  final String? garageAddress;
  final String? garagePhone;
  final String? technicianName;
  final String? carrier;
  final String? airWaybill;
  final String? estimatedDelivery;
  final bool hasInstallation;
  final TrackingStatus status;
  final List<TrackingStep> steps;

  const TrackOrder({
    required this.orderId,
    required this.trackingCode,
    required this.vehicleName,
    required this.partName,
    required this.assignedGarage,
    this.garageAddress,
    this.garagePhone,
    this.technicianName,
    this.carrier,
    this.airWaybill,
    this.estimatedDelivery,
    this.hasInstallation = true,
    required this.status,
    required this.steps,
  });
}
