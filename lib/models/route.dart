import 'bus_stop.dart';

enum TripDirection {
  pickup('Pickup', 'Morning Pickup'),
  drop('Drop', 'Afternoon Drop');

  const TripDirection(this.label, this.fullLabel);
  final String label;
  final String fullLabel;

  static TripDirection fromName(String? value) {
    return TripDirection.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TripDirection.pickup,
    );
  }
}

class BusRoute {
  const BusRoute({
    required this.id,
    required this.name,
    required this.code,
    required this.stops,
  });

  final String id;
  final String name;
  final String code;
  final List<BusStop> stops;

  List<BusStop> orderedStopsFor(TripDirection direction) {
    final sorted = List<BusStop>.from(stops)
      ..sort((a, b) => a.order.compareTo(b.order));
    return direction == TripDirection.pickup
        ? sorted
        : sorted.reversed.toList();
  }
}
