class EmailHistory {
  final String id;
  final String contactId;
  final DateTime date;
  final String notes;

  EmailHistory({
    required this.id,
    required this.contactId,
    required this.date,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'contactId': contactId,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory EmailHistory.fromMap(Map<String, dynamic> map) {
    return EmailHistory(
      id: map['id'],
      contactId: map['contactId'],
      date: DateTime.parse(map['date']),
      notes: map['notes'],
    );
  }
}