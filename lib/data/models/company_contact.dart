/// A saved OJT partner company or supervisor contact for the Find Company screen.
class CompanyContact {
  const CompanyContact({
    required this.id,
    required this.name,
    required this.industry,
    required this.location,
    required this.contactPerson,
    required this.contactEmail,
    required this.notes,
    this.isSaved = true,
  });

  final String id;
  final String name;
  final String industry;
  final String location;
  final String contactPerson;
  final String contactEmail;
  final String notes;
  final bool isSaved;

  CompanyContact copyWith({
    String? id,
    String? name,
    String? industry,
    String? location,
    String? contactPerson,
    String? contactEmail,
    String? notes,
    bool? isSaved,
  }) {
    return CompanyContact(
      id: id ?? this.id,
      name: name ?? this.name,
      industry: industry ?? this.industry,
      location: location ?? this.location,
      contactPerson: contactPerson ?? this.contactPerson,
      contactEmail: contactEmail ?? this.contactEmail,
      notes: notes ?? this.notes,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'industry': industry,
        'location': location,
        'contactPerson': contactPerson,
        'contactEmail': contactEmail,
        'notes': notes,
        'isSaved': isSaved,
      };

  factory CompanyContact.fromMap(Map<dynamic, dynamic> map) {
    return CompanyContact(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      industry: (map['industry'] as String?) ?? '',
      location: (map['location'] as String?) ?? '',
      contactPerson: (map['contactPerson'] as String?) ?? '',
      contactEmail: (map['contactEmail'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
      isSaved: (map['isSaved'] as bool?) ?? true,
    );
  }
}
