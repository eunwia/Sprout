import 'package:hive_flutter/hive_flutter.dart';
import 'package:sprout/core/constants.dart';
import 'package:sprout/data/models/company_contact.dart';
import 'package:sprout/data/models/ojt_log.dart';
import 'package:sprout/data/models/requirement_item.dart';
import 'package:sprout/data/models/student_profile.dart';

/// Offline-first Hive repository for Sprout.
class SproutRepository {
  late Box<dynamic> _settingsBox;
  late Box<dynamic> _logsBox;
  late Box<dynamic> _requirementsBox;
  late Box<dynamic> _companiesBox;

  bool _initialized = false;

  /// Initializes Hive and opens all boxes. Safe to call once at startup.
  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    _settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBox);
    _logsBox = await Hive.openBox<dynamic>(AppConstants.logsBox);
    _requirementsBox =
        await Hive.openBox<dynamic>(AppConstants.requirementsBox);
    _companiesBox = await Hive.openBox<dynamic>(AppConstants.companiesBox);
    _initialized = true;
  }

  /// Permanently clears all saved data across every Hive box.
  Future<void> clearAllData() async {
    await _settingsBox.clear();
    await _logsBox.clear();
    await _requirementsBox.clear();
    await _companiesBox.clear();
  }

  // --- Profile ---

  StudentProfile loadProfile() {
    final raw = _settingsBox.get('profile');
    if (raw is Map) {
      return StudentProfile.fromMap(raw);
    }
    final now = DateTime.now();
    return StudentProfile(
      name: '',
      school: '',
      company: '',
      requiredHours: 300,
      startDate: DateTime(now.year, now.month, now.day),
      hasCompletedOnboarding: false,
    );
  }

  Future<void> saveProfile(StudentProfile profile) async {
    await _settingsBox.put('profile', profile.toMap());
  }

  // --- Logs ---

  List<OjtLog> loadLogs() {
    final items = <OjtLog>[];
    for (final value in _logsBox.values) {
      if (value is Map) {
        items.add(OjtLog.fromMap(value));
      }
    }
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<void> upsertLog(OjtLog log) async {
    await _logsBox.put(log.id, log.toMap());
  }

  Future<void> deleteLog(String id) async {
    await _logsBox.delete(id);
  }

  // --- Requirements ---

  List<RequirementItem> loadRequirements() {
    final items = <RequirementItem>[];
    for (final value in _requirementsBox.values) {
      if (value is Map) {
        items.add(RequirementItem.fromMap(value));
      }
    }
    items.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return items;
  }

  Future<void> upsertRequirement(RequirementItem item) async {
    await _requirementsBox.put(item.id, item.toMap());
  }

  Future<void> deleteRequirement(String id) async {
    await _requirementsBox.delete(id);
  }

  // --- Companies ---

  List<CompanyContact> loadCompanies() {
    final items = <CompanyContact>[];
    for (final value in _companiesBox.values) {
      if (value is Map) {
        items.add(CompanyContact.fromMap(value));
      }
    }
    items.sort((a, b) => a.name.compareTo(b.name));
    return items;
  }

  Future<void> upsertCompany(CompanyContact company) async {
    await _companiesBox.put(company.id, company.toMap());
  }

  Future<void> deleteCompany(String id) async {
    await _companiesBox.delete(id);
  }

  // --- Active Clock Session ---

  Map<String, dynamic>? loadActiveClockSession() {
    final raw = _settingsBox.get('active_clock_session');
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return null;
  }

  Future<void> saveActiveClockSession(Map<String, dynamic> data) async {
    await _settingsBox.put('active_clock_session', data);
  }

  Future<void> clearActiveClockSession() async {
    await _settingsBox.delete('active_clock_session');
  }
}
