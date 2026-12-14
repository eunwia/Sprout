# Sprout — OJT Companion App

**Sprout** is a playful, Duolingo-inspired On-the-Job Training (OJT) companion for students, guided by **Inty** the green sprout mascot. Built with Flutter, Material 3, Riverpod, and offline-first Hive storage.

## Features
- **Splash & 3-Slide Onboarding**: Meet Inty, fill in your Student ID details (name, school, company), and configure your required OJT hours (e.g. 300h or 486h) and start date.
- **Home / Winding Path**: Duolingo-style vertical winding path of weekly nodes (completed, pulsing current with Inty, locked), top stats bar (Streak, XP, Hours), progress ring, and tap-to-inspect weekly logs.
- **Clock In / Out & Live Timer**: Chunky 3D `CLOCK IN` button, live `HH:MM:SS` timer with Inty working, `TAKE A BREAK` coffee-break mode, and `CLOCK OUT` confirmation that saves sessions and awards XP.
- **Daily Journal**: 14-day interactive calendar strip, structured fields for tasks done, lessons learned, and challenges, plus XP rewards and rest-day empty states.
- **Requirements Checklist**: Track MOA, Waiver, Weekly Reports, DTR, Final Report, and Evaluation with `Todo / Submitted / Approved` status chips, due dates, progress bar, and custom document creation.
- **Find Companies**: Searchable offline directory of saved OJT partner companies and recruiter/mentor contacts.
- **Student Profile & ID Card**: Chunky Student ID card featuring Inty, stats overview, 6 earnable badges (`First Day`, `1 Week Streak`, `50 Hours`, `Halfway`, `Paperwork Pro`, `Completed OJT`), Light/Dark theme toggle, and demo data reset.
- **Milestone Celebration Modal & Tips/FAQs**: Full-screen confetti celebrations on milestones and Inty's daily OJT survival tips.

## Project Structure
```text
lib/
  core/        # Theme (light & dark), AppAssets, gamification constants, utils
  data/        # Models, offline Hive repository + seed data, Riverpod providers
  features/    # onboarding, path, clock, journal, requirements, profile, milestones
  shared/      # ChunkyButton, ChunkyCard, MascotBubble, XpChip, StreakChip, Shell
  main.dart
```

## Running the App
1. Ensure Flutter (stable) is installed:
   ```bash
   flutter --version
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run on a connected device, emulator, or Chrome:
   ```bash
   flutter run
   ```
4. Run static analysis and tests:
   ```bash
   flutter analyze
   flutter test
   ```
