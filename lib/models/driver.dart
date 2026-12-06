class Driver {
  const Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.licenseNumber,
  });

  final String id;
  final String name;
  final String phone;
  final String licenseNumber;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'licenseNumber': licenseNumber,
      };

  factory Driver.fromJson(Map<String, dynamic> json) => Driver(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        licenseNumber: json['licenseNumber'] as String,
      );
}
