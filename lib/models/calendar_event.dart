class CalendarEvent {
  final String id;
  final String title;
  final DateTime dateTime;
  final String? contactId;
  final String notes;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.dateTime,
    this.contactId,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'dateTime': dateTime.toIso8601String(),
      'contactId': contactId,
      'notes': notes,
    };
  }

  factory CalendarEvent.fromMap(Map<String, dynamic> map) {
    return CalendarEvent(
      id: map['id'],
      title: map['title'],
      dateTime: DateTime.parse(map['dateTime']),
      contactId: map['contactId'],
      notes: map['notes'] ?? '',
    );
  }

  CalendarEvent copyWith({
    String? id,
    String? title,
    DateTime? dateTime,
    String? contactId,
    String? notes,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      contactId: contactId ?? this.contactId,
      notes: notes ?? this.notes,
    );
  }
}