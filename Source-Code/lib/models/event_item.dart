enum OccasionType {
  birthday('Birthday'),
  anniversary('Anniversary'),
  custom('Custom Special Day');

  const OccasionType(this.label);
  final String label;
}

class EventItem {
  const EventItem({
    required this.name,
    required this.relationship,
    required this.occasionType,
    required this.date,
    this.customOccasion,
    this.notes,
  });

  final String name;
  final String relationship;
  final OccasionType occasionType;
  final DateTime date;
  final String? customOccasion;
  final String? notes;

  String get displayOccasion =>
      occasionType == OccasionType.custom && (customOccasion?.trim().isNotEmpty ?? false)
          ? customOccasion!.trim()
          : occasionType.label;

  String get dateLabel {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  bool get isRecurringYearly =>
      occasionType == OccasionType.birthday || occasionType == OccasionType.anniversary;

  int get daysUntil {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var next = isRecurringYearly
        ? DateTime(now.year, date.month, date.day)
        : DateTime(date.year, date.month, date.day);
    if (isRecurringYearly && next.isBefore(today)) {
      next = DateTime(now.year + 1, date.month, date.day);
    }
    return next.difference(today).inDays;
  }

  String get daysLeftLabel {
    final diff = daysUntil;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff > 1) return 'In $diff days';
    return 'Passed';
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'relationship': relationship,
        'occasionType': occasionType.name,
        'date': date.toIso8601String(),
        'customOccasion': customOccasion,
        'notes': notes,
      };

  factory EventItem.fromJson(Map<String, dynamic> json) {
    final typeName = json['occasionType'] as String? ?? OccasionType.birthday.name;
    final type = OccasionType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => OccasionType.custom,
    );
    return EventItem(
      name: json['name'] as String? ?? 'Unnamed',
      relationship: json['relationship'] as String? ?? 'Other',
      occasionType: type,
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      customOccasion: json['customOccasion'] as String?,
      notes: json['notes'] as String?,
    );
  }
}
