class BusStaff {
  const BusStaff({
    required this.id,
    required this.employeeCode,
    required this.name,
    required this.mobile,
    required this.role,
    required this.assignedBusId,
  });

  final String id;
  final String employeeCode;
  final String name;
  final String mobile;
  final String role;
  final String assignedBusId;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'BS';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'employeeCode': employeeCode,
        'name': name,
        'mobile': mobile,
        'role': role,
        'assignedBusId': assignedBusId,
      };

  factory BusStaff.fromJson(Map<String, dynamic> json) => BusStaff(
        id: json['id'] as String,
        employeeCode: json['employeeCode'] as String,
        name: json['name'] as String,
        mobile: json['mobile'] as String,
        role: json['role'] as String,
        assignedBusId: json['assignedBusId'] as String,
      );
}
