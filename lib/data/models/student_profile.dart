/// Persistent student OJT profile and app preferences.
class StudentProfile {
  const StudentProfile({
    required this.name,
    required this.school,
    required this.company,
    required this.requiredHours,
    required this.startDate,
    this.course = 'BS Computer Science',
    this.studentId = '2023-01482',
    this.hasCompletedOnboarding = false,
    this.darkMode = false,
    this.seenBadges = const [],
    this.bonusXp = 0,
  });

  final String name;
  final String school;
  final String company;
  final double requiredHours;
  final DateTime startDate;
  final String course;
  final String studentId;
  final bool hasCompletedOnboarding;
  final bool darkMode;
  final List<String> seenBadges;
  final int bonusXp;

  StudentProfile copyWith({
    String? name,
    String? school,
    String? company,
    double? requiredHours,
    DateTime? startDate,
    String? course,
    String? studentId,
    bool? hasCompletedOnboarding,
    bool? darkMode,
    List<String>? seenBadges,
    int? bonusXp,
  }) {
    return StudentProfile(
      name: name ?? this.name,
      school: school ?? this.school,
      company: company ?? this.company,
      requiredHours: requiredHours ?? this.requiredHours,
      startDate: startDate ?? this.startDate,
      course: course ?? this.course,
      studentId: studentId ?? this.studentId,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      darkMode: darkMode ?? this.darkMode,
      seenBadges: seenBadges ?? this.seenBadges,
      bonusXp: bonusXp ?? this.bonusXp,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'school': school,
        'company': company,
        'requiredHours': requiredHours,
        'startDate': startDate.toIso8601String(),
        'course': course,
        'studentId': studentId,
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'darkMode': darkMode,
        'seenBadges': seenBadges,
        'bonusXp': bonusXp,
      };

  factory StudentProfile.fromMap(Map<dynamic, dynamic> map) {
    return StudentProfile(
      name: (map['name'] as String?) ?? 'Maya Santos',
      school: (map['school'] as String?) ?? 'State University of Technology',
      company: (map['company'] as String?) ?? 'BrightLeaf Digital Labs',
      requiredHours: ((map['requiredHours'] as num?) ?? 300).toDouble(),
      startDate: DateTime.tryParse((map['startDate'] as String?) ?? '') ??
          DateTime.now().subtract(const Duration(days: 24)),
      course: (map['course'] as String?) ?? 'BS Computer Science',
      studentId: (map['studentId'] as String?) ?? '2023-01482',
      hasCompletedOnboarding: (map['hasCompletedOnboarding'] as bool?) ?? false,
      darkMode: (map['darkMode'] as bool?) ?? false,
      seenBadges: ((map['seenBadges'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      bonusXp: (map['bonusXp'] as int?) ?? 0,
    );
  }
}
