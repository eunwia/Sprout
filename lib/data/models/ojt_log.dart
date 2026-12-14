/// Represents a single OJT work session or daily journal log entry.
class OjtLog {
  const OjtLog({
    required this.id,
    required this.date,
    required this.hoursLogged,
    required this.tasksDone,
    required this.whatILearned,
    required this.challenges,
    required this.xpEarned,
    this.clockInTime,
    this.clockOutTime,
    this.isJournalEntry = true,
  });

  final String id;
  final DateTime date;
  final double hoursLogged;
  final String tasksDone;
  final String whatILearned;
  final String challenges;
  final int xpEarned;
  final DateTime? clockInTime;
  final DateTime? clockOutTime;
  final bool isJournalEntry;

  OjtLog copyWith({
    String? id,
    DateTime? date,
    double? hoursLogged,
    String? tasksDone,
    String? whatILearned,
    String? challenges,
    int? xpEarned,
    DateTime? clockInTime,
    DateTime? clockOutTime,
    bool? isJournalEntry,
  }) {
    return OjtLog(
      id: id ?? this.id,
      date: date ?? this.date,
      hoursLogged: hoursLogged ?? this.hoursLogged,
      tasksDone: tasksDone ?? this.tasksDone,
      whatILearned: whatILearned ?? this.whatILearned,
      challenges: challenges ?? this.challenges,
      xpEarned: xpEarned ?? this.xpEarned,
      clockInTime: clockInTime ?? this.clockInTime,
      clockOutTime: clockOutTime ?? this.clockOutTime,
      isJournalEntry: isJournalEntry ?? this.isJournalEntry,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'hoursLogged': hoursLogged,
        'tasksDone': tasksDone,
        'whatILearned': whatILearned,
        'challenges': challenges,
        'xpEarned': xpEarned,
        'clockInTime': clockInTime?.toIso8601String(),
        'clockOutTime': clockOutTime?.toIso8601String(),
        'isJournalEntry': isJournalEntry,
      };

  factory OjtLog.fromMap(Map<dynamic, dynamic> map) {
    return OjtLog(
      id: (map['id'] as String?) ?? '',
      date: DateTime.tryParse((map['date'] as String?) ?? '') ?? DateTime.now(),
      hoursLogged: ((map['hoursLogged'] as num?) ?? 0).toDouble(),
      tasksDone: (map['tasksDone'] as String?) ?? '',
      whatILearned: (map['whatILearned'] as String?) ?? '',
      challenges: (map['challenges'] as String?) ?? '',
      xpEarned: (map['xpEarned'] as int?) ?? 0,
      clockInTime: map['clockInTime'] != null
          ? DateTime.tryParse(map['clockInTime'] as String)
          : null,
      clockOutTime: map['clockOutTime'] != null
          ? DateTime.tryParse(map['clockOutTime'] as String)
          : null,
      isJournalEntry: (map['isJournalEntry'] as bool?) ?? true,
    );
  }
}
