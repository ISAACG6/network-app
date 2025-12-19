class MeetingHistory {
  final String id;
  final String contactId;
  final DateTime dateTime;
  final String notes;

  MeetingHistory({
    required this.id,
    required this.contactId,
    required this.dateTime,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'contactId': contactId,
      'dateTime': dateTime.toIso8601String(),
      'notes': notes,
    };
  }

  factory MeetingHistory.fromMap(Map<String, dynamic> map) {
    return MeetingHistory(
      id: map['id'],
      contactId: map['contactId'],
      dateTime: DateTime.parse(map['dateTime']),
      notes: map['notes'],
    );
  }
}