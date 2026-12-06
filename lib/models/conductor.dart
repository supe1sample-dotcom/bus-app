class Conductor {
  const Conductor({
    required this.id,
    required this.name,
    required this.phone,
    required this.badgeNumber,
  });

  final String id;
  final String name;
  final String phone;
  final String badgeNumber;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'badgeNumber': badgeNumber,
      };

  factory Conductor.fromJson(Map<String, dynamic> json) => Conductor(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        badgeNumber: json['badgeNumber'] as String,
      );
}
