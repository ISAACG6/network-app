class Contact {
  final String id;
  final String firstName;
  final String lastName;
  final String company;
  final String role;
  final String referredBy;
  final DateTime createdAt;

  Contact({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.company,
    required this.role,
    required this.referredBy,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';
  
  String get initials {
    final first = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final last = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$first$last';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'company': company,
      'role': role,
      'referredBy': referredBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      company: map['company'],
      role: map['role'],
      referredBy: map['referredBy'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Contact copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? company,
    String? role,
    String? referredBy,
    DateTime? createdAt,
  }) {
    return Contact(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      company: company ?? this.company,
      role: role ?? this.role,
      referredBy: referredBy ?? this.referredBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
