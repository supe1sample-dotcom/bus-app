class BusStop {
  const BusStop({
    required this.id,
    required this.name,
    required this.landmark,
    required this.order,
    required this.pickupScheduledTime,
    required this.dropScheduledTime,
  });

  final String id;
  final String name;
  final String landmark;
  final int order;
  final String pickupScheduledTime;
  final String dropScheduledTime;
}
