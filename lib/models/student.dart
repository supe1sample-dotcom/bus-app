class Student {
  const Student({
    required this.id,
    required this.name,
    required this.className,
    required this.section,
    required this.stopId,
    required this.stopName,
    required this.guardianPhone,
  });

  final String id;
  final String name;
  final String className;
  final String section;
  final String stopId;
  final String stopName;
  final String guardianPhone;

  String get classSectionLabel => '$className - $section';

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'ST';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
