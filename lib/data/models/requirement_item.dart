/// Workflow status for an OJT document requirement.
enum RequirementStatus {
  todo,
  submitted,
  approved;

  String get label => switch (this) {
        RequirementStatus.todo => 'Todo',
        RequirementStatus.submitted => 'Submitted',
        RequirementStatus.approved => 'Approved',
      };

  RequirementStatus get next => switch (this) {
        RequirementStatus.todo => RequirementStatus.submitted,
        RequirementStatus.submitted => RequirementStatus.approved,
        RequirementStatus.approved => RequirementStatus.todo,
      };
}

/// An OJT document checklist item (e.g., MOA, Waiver, DTR, Evaluation).
class RequirementItem {
  const RequirementItem({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.dueDate,
    required this.category,
    this.xpAwarded = 0,
  });

  final String id;
  final String title;
  final String description;
  final RequirementStatus status;
  final DateTime dueDate;
  final String category;
  final int xpAwarded;

  RequirementItem copyWith({
    String? id,
    String? title,
    String? description,
    RequirementStatus? status,
    DateTime? dueDate,
    String? category,
    int? xpAwarded,
  }) {
    return RequirementItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      xpAwarded: xpAwarded ?? this.xpAwarded,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'status': status.name,
        'dueDate': dueDate.toIso8601String(),
        'category': category,
        'xpAwarded': xpAwarded,
      };

  factory RequirementItem.fromMap(Map<dynamic, dynamic> map) {
    final statusStr = (map['status'] as String?) ?? 'todo';
    final status = RequirementStatus.values.firstWhere(
      (s) => s.name == statusStr,
      orElse: () => RequirementStatus.todo,
    );
    return RequirementItem(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      status: status,
      dueDate:
          DateTime.tryParse((map['dueDate'] as String?) ?? '') ?? DateTime.now(),
      category: (map['category'] as String?) ?? 'General',
      xpAwarded: (map['xpAwarded'] as int?) ?? 0,
    );
  }
}
