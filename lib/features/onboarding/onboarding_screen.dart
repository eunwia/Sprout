import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/chunky_card.dart';

/// 3-slide Duolingo-style onboarding collecting the student's name, school,
/// company, required OJT hours, and start date.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _pageIndex = 0;

  late final TextEditingController _nameController;
  late final TextEditingController _schoolController;
  late final TextEditingController _courseController;
  late final TextEditingController _companyController;
  late final TextEditingController _hoursController;
  late DateTime _startDate;
  String? _nameError;
  String? _schoolError;

  static const _presetHours = [240, 300, 486, 600];

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    _nameController = TextEditingController(text: profile.name);
    _schoolController = TextEditingController(text: profile.school);
    _courseController = TextEditingController(text: profile.course);
    _companyController = TextEditingController(text: profile.company);
    _hoursController =
        TextEditingController(text: profile.requiredHours.toInt().toString());
    _startDate = profile.startDate;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _schoolController.dispose();
    _courseController.dispose();
    _companyController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  bool _validateProfileStep() {
    final nameEmpty = _nameController.text.trim().isEmpty;
    final schoolEmpty = _schoolController.text.trim().isEmpty;
    setState(() {
      _nameError = nameEmpty ? 'Please enter your name' : null;
      _schoolError = schoolEmpty ? 'Please enter your school or university' : null;
    });
    return !nameEmpty && !schoolEmpty;
  }

  void _nextSlide() {
    if (_pageIndex == 1 && !_validateProfileStep()) {
      return;
    }
    if (_pageIndex < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _previousSlide() {
    if (_pageIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2032),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _finishOnboarding() async {
    final parsedHours = double.tryParse(_hoursController.text.trim()) ?? 300;
    await ref.read(profileProvider.notifier).completeOnboarding(
          name: _nameController.text,
          school: _schoolController.text,
          course: _courseController.text,
          company: _companyController.text,
          requiredHours: parsedHours.clamp(20, 2000),
          startDate: _startDate,
        );
    if (!mounted) return;
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_pageIndex + 1) / 3;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top progress bar & back button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: _pageIndex > 0
                        ? IconButton(
                            onPressed: _previousSlide,
                            icon: const Icon(Icons.arrow_back_rounded),
                            tooltip: 'Back',
                          )
                        : null,
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 300),
                        builder: (context, value, _) =>
                            LinearProgressIndicator(
                          value: value,
                          minHeight: 14,
                          backgroundColor: context.cardBorder,
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_pageIndex + 1}/3',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _pageIndex = i),
                children: [
                  _buildWelcomeSlide(),
                  _buildProfileSlide(),
                  _buildGoalSlide(),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: ChunkyButton(
                label: _pageIndex == 2 ? 'START MY OJT!' : 'CONTINUE',
                icon: _pageIndex == 2
                    ? Icons.rocket_launch_rounded
                    : Icons.arrow_forward_rounded,
                onPressed: _nextSlide,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSlide() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Image.asset(
            AppAssets.intyStandStill,
            width: 190,
            height: 190,
            fit: BoxFit.contain,
          )
              .animate()
              .scale(
                begin: const Offset(0.85, 0.85),
                end: const Offset(1, 1),
                duration: 480.ms,
                curve: Curves.elasticOut,
              )
              .fadeIn(),
          const SizedBox(height: 20),
          Text(
            'Hi there! I\'m Inty!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: 30,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            'Welcome to Sprout — your cheerful OJT companion! Log hours, build streaks, track paperwork, and grow from Seedling to Tree.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: context.mutedText,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 24),
          ChunkyCard(
            color: context.isDark
                ? AppColors.darkSurface
                : AppColors.primarySoft,
            borderColor: AppColors.primary,
            child: const Column(
              children: [
                _FeatureRow(
                  icon: Icons.route_rounded,
                  color: AppColors.primary,
                  text: 'Follow a winding OJT path week by week',
                ),
                SizedBox(height: 12),
                _FeatureRow(
                  icon: Icons.bolt_rounded,
                  color: AppColors.amberShadow,
                  text: 'Earn XP, streaks, and badges for every log',
                ),
                SizedBox(height: 12),
                _FeatureRow(
                  icon: Icons.assignment_turned_in_rounded,
                  color: AppColors.sky,
                  text: 'Stay on top of MOA, DTR, and evaluations',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSlide() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Image.asset(
              AppAssets.intySearching,
              width: 148,
              height: 148,
              fit: BoxFit.contain,
            ).animate().scale(duration: 420.ms, curve: Curves.elasticOut),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Tell me about your OJT!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'We\'ll print this right onto your Sprout Student ID.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.mutedText,
                  ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Your Name *', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
            decoration: InputDecoration(
              hintText: 'e.g. Maya Santos',
              prefixIcon: const Icon(Icons.person_rounded),
              errorText: _nameError,
            ),
          ),
          const SizedBox(height: 14),
          Text('School / University *',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          TextField(
            controller: _schoolController,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) {
              if (_schoolError != null) setState(() => _schoolError = null);
            },
            decoration: InputDecoration(
              hintText: 'e.g. State University of Technology',
              prefixIcon: const Icon(Icons.school_rounded),
              errorText: _schoolError,
            ),
          ),
          const SizedBox(height: 14),
          Text('Course / Program (Optional)',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          TextField(
            controller: _courseController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'e.g. BS Information Technology',
              prefixIcon: Icon(Icons.menu_book_rounded),
            ),
          ),
          const SizedBox(height: 14),
          Text('Host Company (Optional)',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          TextField(
            controller: _companyController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'e.g. BrightLeaf Digital Labs (you can add later)',
              prefixIcon: Icon(Icons.business_rounded),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalSlide() {
    final currentHours = int.tryParse(_hoursController.text.trim()) ?? 300;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Image.asset(
              AppAssets.intyMilestoneAchieved,
              width: 152,
              height: 152,
              fit: BoxFit.contain,
            ).animate().scale(duration: 420.ms, curve: Curves.elasticOut),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Set your OJT goal!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'Pick your required hours and start date. You can edit these anytime.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.mutedText,
                  ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Required OJT Hours',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _presetHours.map((h) {
              final selected = currentHours == h;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _hoursController.text = h.toString());
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primarySoft
                        : context.cardSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          selected ? AppColors.primary : context.cardBorder,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    '${h}h',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: selected
                          ? AppColors.primaryShadow
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _hoursController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Custom hours (e.g. 486)',
              prefixIcon: Icon(Icons.schedule_rounded),
              suffixText: 'hours',
            ),
          ),
          const SizedBox(height: 18),
          Text('OJT Start Date', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ChunkyCard(
            onTap: _pickStartDate,
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppUtils.formatShortDate(_startDate),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  'CHANGE',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.primary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );
  }
}
