import 'package:hive_flutter/hive_flutter.dart';
import 'package:sprout/core/constants.dart';
import 'package:sprout/data/models/company_contact.dart';
import 'package:sprout/data/models/ojt_log.dart';
import 'package:sprout/data/models/requirement_item.dart';
import 'package:sprout/data/models/student_profile.dart';

/// Offline-first Hive repository for Sprout.
/// Seeds realistic demo data on first launch so every screen is rich and usable.
class SproutRepository {
  late Box<dynamic> _settingsBox;
  late Box<dynamic> _logsBox;
  late Box<dynamic> _requirementsBox;
  late Box<dynamic> _companiesBox;

  bool _initialized = false;

  /// Initializes Hive and opens all boxes. Safe to call once at startup.
  Future<void> init({bool seedIfEmpty = true}) async {
    if (_initialized) return;
    await Hive.initFlutter();
    _settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBox);
    _logsBox = await Hive.openBox<dynamic>(AppConstants.logsBox);
    _requirementsBox =
        await Hive.openBox<dynamic>(AppConstants.requirementsBox);
    _companiesBox = await Hive.openBox<dynamic>(AppConstants.companiesBox);
    _initialized = true;

    if (seedIfEmpty && _settingsBox.get('seeded') != true) {
      await seedDemoData(markOnboardingComplete: false);
    }
  }

  /// Populates realistic OJT demo data across all boxes.
  Future<void> seedDemoData({bool markOnboardingComplete = false}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startDate = today.subtract(const Duration(days: 22));

    final profile = StudentProfile(
      name: 'Maya Santos',
      school: 'State University of Technology',
      company: 'BrightLeaf Digital Labs',
      requiredHours: 300,
      startDate: startDate,
      course: 'BS Computer Science',
      studentId: '2023-01482',
      hasCompletedOnboarding: markOnboardingComplete,
      darkMode: false,
      seenBadges: const ['first_day', 'fifty_hours'],
      bonusXp: 50,
    );

    await saveProfile(profile);

    await _logsBox.clear();
    final demoLogs = <OjtLog>[
      // Week 1
      OjtLog(
        id: 'log_1',
        date: today.subtract(const Duration(days: 21)),
        hoursLogged: 8.0,
        tasksDone:
            'Attended company orientation, set up dev environment, and met the mobile engineering team.',
        whatILearned:
            'How the team runs daily standups and organizes sprint tickets in Jira.',
        challenges:
            'Configuring VPN and local build tools took a little extra time.',
        xpEarned: 230,
        clockInTime: today
            .subtract(const Duration(days: 21))
            .add(const Duration(hours: 8, minutes: 30)),
        clockOutTime: today
            .subtract(const Duration(days: 21))
            .add(const Duration(hours: 16, minutes: 30)),
      ),
      OjtLog(
        id: 'log_2',
        date: today.subtract(const Duration(days: 20)),
        hoursLogged: 8.0,
        tasksDone:
            'Explored the existing codebase and fixed two minor UI alignment bugs.',
        whatILearned:
            'Git branching conventions and how code reviews work in production.',
        challenges: 'Tracing nested widget layouts in a large codebase.',
        xpEarned: 230,
      ),
      OjtLog(
        id: 'log_3',
        date: today.subtract(const Duration(days: 19)),
        hoursLogged: 8.0,
        tasksDone:
            'Paired with senior dev on API integration and wrote unit tests for the auth service.',
        whatILearned:
            'Mocking HTTP responses cleanly so tests run fast offline.',
        challenges: 'Understanding edge cases for expired refresh tokens.',
        xpEarned: 230,
      ),
      OjtLog(
        id: 'log_4',
        date: today.subtract(const Duration(days: 18)),
        hoursLogged: 8.0,
        tasksDone:
            'Built reusable empty-state cards and documented component props.',
        whatILearned: 'Design tokens keep spacing and typography consistent.',
        challenges: 'Matching Figma padding specs on smaller screens.',
        xpEarned: 230,
      ),
      // Week 2
      OjtLog(
        id: 'log_5',
        date: today.subtract(const Duration(days: 14)),
        hoursLogged: 8.5,
        tasksDone:
            'Implemented the notifications list screen and pull-to-refresh.',
        whatILearned:
            'Handling loading, empty, and error states gracefully in Riverpod.',
        challenges: 'Avoiding duplicate network calls during rapid refreshes.',
        xpEarned: 242,
      ),
      OjtLog(
        id: 'log_6',
        date: today.subtract(const Duration(days: 13)),
        hoursLogged: 8.0,
        tasksDone:
            'Joined QA bug bash and resolved 4 responsive layout issues on tablet.',
        whatILearned:
            'Testing with larger font scales catches overflow bugs early.',
        challenges: 'Long usernames overflowing inside narrow header chips.',
        xpEarned: 230,
      ),
      OjtLog(
        id: 'log_7',
        date: today.subtract(const Duration(days: 12)),
        hoursLogged: 8.0,
        tasksDone:
            'Created dark mode color mappings and verified contrast ratios.',
        whatILearned: 'WCAG AA contrast rules for readable secondary labels.',
        challenges: 'Balancing brand green vibrancy on dark surfaces.',
        xpEarned: 230,
      ),
      OjtLog(
        id: 'log_8',
        date: today.subtract(const Duration(days: 11)),
        hoursLogged: 7.5,
        tasksDone:
            'Presented Week 2 sprint demo to the product manager and interns.',
        whatILearned:
            'Structuring a 3-minute demo around user value instead of code.',
        challenges: 'Keeping nerves calm while live-demoing on a big screen.',
        xpEarned: 217,
      ),
      // Week 3 (Active 5-day streak leading up to today!)
      OjtLog(
        id: 'log_9',
        date: today.subtract(const Duration(days: 4)),
        hoursLogged: 8.0,
        tasksDone:
            'Refactored local caching layer using Hive and added offline banner.',
        whatILearned: 'Designing offline-first flows makes mobile apps snappy.',
        challenges: 'Migrating old preference keys without losing user state.',
        xpEarned: 230,
      ),
      OjtLog(
        id: 'log_10',
        date: today.subtract(const Duration(days: 3)),
        hoursLogged: 8.0,
        tasksDone:
            'Added search filter and debounced query input on partner directory.',
        whatILearned: 'Simple client-side filtering feels instant for small lists.',
        challenges: 'Keeping keyboard focus smooth while filtering.',
        xpEarned: 230,
      ),
      OjtLog(
        id: 'log_11',
        date: today.subtract(const Duration(days: 2)),
        hoursLogged: 8.0,
        tasksDone:
            'Wrote widget tests for onboarding and clock-in timer controls.',
        whatILearned: 'Using pumpAndSettle vs pump for repeating animations.',
        challenges: 'Testing timer ticks deterministically.',
        xpEarned: 230,
      ),
      OjtLog(
        id: 'log_12',
        date: today.subtract(const Duration(days: 1)),
        hoursLogged: 8.0,
        tasksDone:
            'Reviewed supervisor feedback and polished the weekly DTR summary.',
        whatILearned:
            'Keeping daily logs updated saves hours at the end of the week!',
        challenges: 'Estimating remaining tasks for next week\'s sprint.',
        xpEarned: 230,
      ),
      OjtLog(
        id: 'log_13',
        date: today,
        hoursLogged: 4.0,
        tasksDone:
            'Morning standup and drafted feature specs for the analytics card.',
        whatILearned: 'Writing clear acceptance criteria before coding.',
        challenges: 'Scoping v1 features to fit the internship timeline.',
        xpEarned: 130,
      ),
    ];

    for (final log in demoLogs) {
      await _logsBox.put(log.id, log.toMap());
    }

    await _requirementsBox.clear();
    final demoRequirements = <RequirementItem>[
      RequirementItem(
        id: 'req_moa',
        title: 'Memorandum of Agreement (MOA)',
        description: 'Signed by university coordinator and host company HR.',
        status: RequirementStatus.approved,
        dueDate: startDate.add(const Duration(days: 5)),
        category: 'Pre-OJT',
        xpAwarded: AppConstants.xpPerDocumentApproved,
      ),
      RequirementItem(
        id: 'req_waiver',
        title: 'Parent / Guardian Waiver',
        description: 'Notarized consent form and medical clearance.',
        status: RequirementStatus.approved,
        dueDate: startDate.add(const Duration(days: 5)),
        category: 'Pre-OJT',
        xpAwarded: AppConstants.xpPerDocumentApproved,
      ),
      RequirementItem(
        id: 'req_weekly',
        title: 'Weekly Accomplishment Reports',
        description: 'Compiled weekly tasks signed by immediate supervisor.',
        status: RequirementStatus.submitted,
        dueDate: today.add(const Duration(days: 3)),
        category: 'Ongoing',
        xpAwarded: AppConstants.xpPerDocumentSubmitted,
      ),
      RequirementItem(
        id: 'req_dtr',
        title: 'Daily Time Record (DTR)',
        description: 'Verified log of daily clock-in and clock-out hours.',
        status: RequirementStatus.submitted,
        dueDate: today.add(const Duration(days: 7)),
        category: 'Ongoing',
        xpAwarded: AppConstants.xpPerDocumentSubmitted,
      ),
      RequirementItem(
        id: 'req_final',
        title: 'Final OJT Narrative Report',
        description: 'Reflection paper, project portfolio, and certificates.',
        status: RequirementStatus.todo,
        dueDate: today.add(const Duration(days: 35)),
        category: 'Final',
        xpAwarded: 0,
      ),
      RequirementItem(
        id: 'req_eval',
        title: 'Supervisor Performance Evaluation',
        description: 'Sealed evaluation form graded by your OJT mentor.',
        status: RequirementStatus.todo,
        dueDate: today.add(const Duration(days: 38)),
        category: 'Final',
        xpAwarded: 0,
      ),
    ];

    for (final req in demoRequirements) {
      await _requirementsBox.put(req.id, req.toMap());
    }

    await _companiesBox.clear();
    final demoCompanies = <CompanyContact>[
      const CompanyContact(
        id: 'comp_1',
        name: 'BrightLeaf Digital Labs',
        industry: 'Mobile & Web Engineering',
        location: 'Makati City • Hybrid',
        contactPerson: 'Engr. Marco Reyes',
        contactEmail: 'internships@brightleaf.dev',
        notes: 'Current host company. Great mentorship and weekly design crits!',
        isSaved: true,
      ),
      const CompanyContact(
        id: 'comp_2',
        name: 'CloudHarbor Systems',
        industry: 'Cloud & DevOps',
        location: 'BGC, Taguig • Remote-friendly',
        contactPerson: 'Clara Lim (Tech Recruiter)',
        contactEmail: 'campus@cloudharbor.io',
        notes: 'Accepts 300–500h IT/CS interns every semester.',
        isSaved: true,
      ),
      const CompanyContact(
        id: 'comp_3',
        name: 'PixelCraft Studio',
        industry: 'UI/UX & Product Design',
        location: 'Quezon City • Onsite',
        contactPerson: 'Jules Navarro',
        contactEmail: 'hello@pixelcraft.studio',
        notes: 'Strong Figma workflow and portfolio reviews.',
        isSaved: false,
      ),
      const CompanyContact(
        id: 'comp_4',
        name: 'Verde Analytics PH',
        industry: 'Data Science & AI',
        location: 'Ortigas, Pasig • Hybrid',
        contactPerson: 'Dr. Nina Villanueva',
        contactEmail: 'ojt@verdeanalytics.ph',
        notes: 'Python & SQL internship track with stipend.',
        isSaved: true,
      ),
      const CompanyContact(
        id: 'comp_5',
        name: 'KayaPay FinTech',
        industry: 'Financial Technology',
        location: 'Cebu IT Park • Hybrid',
        contactPerson: 'Paolo Mendoza',
        contactEmail: 'talent@kayapay.com',
        notes: 'Flutter & backend engineering internship cohort.',
        isSaved: false,
      ),
    ];

    for (final comp in demoCompanies) {
      await _companiesBox.put(comp.id, comp.toMap());
    }

    await _settingsBox.put('seeded', true);
  }

  // --- Profile ---

  StudentProfile loadProfile() {
    final raw = _settingsBox.get('profile');
    if (raw is Map) {
      return StudentProfile.fromMap(raw);
    }
    return StudentProfile(
      name: 'Maya Santos',
      school: 'State University of Technology',
      company: 'BrightLeaf Digital Labs',
      requiredHours: 300,
      startDate: DateTime.now().subtract(const Duration(days: 22)),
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
}
