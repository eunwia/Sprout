/// Central registry for all image assets used in Sprout.
/// Always reference images through [AppAssets] constants—never hardcode paths.
abstract final class AppAssets {
  static const String _base = 'assets/';

  /// Default pose, splash, loading
  static const String intyStandStill = '${_base}inty_stand_still.webp';

  /// Clock in / clock out screen
  static const String intyClockIn = '${_base}inty_clock_in.webp';

  /// Active work session timer
  static const String intyWorking = '${_base}inty_working.webp';

  /// Current milestone node on the OJT path
  static const String intyWorkstation = '${_base}inty_workstation.webp';

  /// Daily journal / log entry
  static const String intyTakingNotes = '${_base}inty_taking_notes.webp';

  /// Requirements and documents checklist
  static const String intyPaperworks = '${_base}inty_paperworks.webp';

  /// Find companies / search, empty search results
  static const String intySearching = '${_base}inty_searching.webp';

  /// Tips, FAQs, help, "are you sure?" dialogs
  static const String intyThinking = '${_base}inty_thinking.webp';

  /// Profile, student ID card
  static const String intyId = '${_base}inty_id.webp';

  /// Milestone and badge unlocked, completion
  static const String intyMilestoneAchieved =
      '${_base}inty_milestone_achieved.webp';

  /// Rest day, empty states, break reminders
  static const String intyCoffeeBreak = '${_base}inty_coffee_break.webp';

  /// App icon / splash logo reference
  static const String sproutReference = '${_base}sprout_reference.webp';
}
