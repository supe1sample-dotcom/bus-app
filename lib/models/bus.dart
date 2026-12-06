enum BusOperationalStatus {
  notStarted('Not Started'),
  running('Running'),
  completed('Completed');

  const BusOperationalStatus(this.label);
  final String label;
}

class Bus {
  const Bus({
    required this.id,
    required this.busNumber,
    required this.registrationNumber,
    required this.capacity,
    required this.driverId,
    required this.conductorId,
    required this.routeId,
    this.status = BusOperationalStatus.notStarted,
  });

  final String id;
  final String busNumber;
  final String registrationNumber;
  final int capacity;
  final String driverId;
  final String conductorId;
  final String routeId;
  final BusOperationalStatus status;

  Bus copyWith({BusOperationalStatus? status}) {
    return Bus(
      id: id,
      busNumber: busNumber,
      registrationNumber: registrationNumber,
      capacity: capacity,
      driverId: driverId,
      conductorId: conductorId,
      routeId: routeId,
      status: status ?? this.status,
    );
  }
}
