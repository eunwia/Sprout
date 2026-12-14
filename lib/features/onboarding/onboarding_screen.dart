import 'package:flutter/services.dart';
import 'dart:math' as math;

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
      body: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _OnboardingBackdropPainter(
                    isDark: context.isDark,
                    accent: context.accent,
                    accentLight: context.accentLight,
                    pageIndex: _pageIndex,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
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
                              valueColor: AlwaysStoppedAnimation(
                                context.accent,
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
        ],
      ),
    );
  }

  Widget _buildWelcomeSlide() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const SizedBox(height: 12),
          const _AnimatedOnboardingMascot(
            assetPath: AppAssets.intyStandStill,
            size: 184,
            tiltRadians: 0.04,
          ),
          const SizedBox(height: 18),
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
          const Center(
            child: _AnimatedOnboardingMascot(
              assetPath: AppAssets.intySearching,
              size: 146,
              tiltRadians: 0.055,
            ),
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
          const Center(
            child: _AnimatedOnboardingMascot(
              assetPath: AppAssets.intyMilestoneAchieved,
              size: 150,
              tiltRadians: 0.05,
            ),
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

/// Brings static Inty PNG illustrations to life with a soft halo, grounded
/// shadow, gentle floating bounce, playful tilt, and twinkling sparkles.
class _AnimatedOnboardingMascot extends StatelessWidget {
  const _AnimatedOnboardingMascot({
    required this.assetPath,
    required this.size,
    this.tiltRadians = 0.045,
  });

  final String assetPath;
  final double size;
  final double tiltRadians;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget mascot = Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    Widget shadow = Container(
      width: size * 0.56,
      height: 14,
      decoration: BoxDecoration(
        color: (context.isDark ? Colors.black : AppColors.primaryShadow)
            .withValues(alpha: context.isDark ? 0.38 : 0.16),
        borderRadius: BorderRadius.circular(100),
      ),
    );

    Widget sparkleTop = Icon(
      Icons.auto_awesome_rounded,
      size: 20,
      color: AppColors.amber.withValues(alpha: 0.92),
    );

    Widget sparkleSide = Icon(
      Icons.eco_rounded,
      size: 18,
      color: context.accent.withValues(alpha: 0.78),
    );

    if (!disableAnimations) {
      mascot = mascot
          .animate()
          .scale(
            begin: const Offset(0.84, 0.84),
            end: const Offset(1, 1),
            duration: 460.ms,
            curve: Curves.elasticOut,
          )
          .fadeIn(duration: 280.ms)
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(
            begin: 0,
            end: -9,
            duration: 1500.ms,
            curve: Curves.easeInOutSine,
          )
          .rotate(
            begin: -tiltRadians,
            end: tiltRadians,
            duration: 1800.ms,
            curve: Curves.easeInOutSine,
          )
          .scale(
            begin: const Offset(1.0, 0.985),
            end: const Offset(1.025, 1.02),
            duration: 1500.ms,
            curve: Curves.easeInOutSine,
          );

      shadow = shadow
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleX(
            begin: 1.0,
            end: 0.82,
            duration: 1500.ms,
            curve: Curves.easeInOutSine,
          );

      sparkleTop = sparkleTop
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scale(
            begin: const Offset(0.75, 0.75),
            end: const Offset(1.18, 1.18),
            duration: 1200.ms,
            curve: Curves.easeInOut,
          )
          .fade(begin: 0.55, end: 1.0, duration: 1200.ms);

      sparkleSide = sparkleSide
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(
            begin: 2,
            end: -6,
            duration: 1700.ms,
            curve: Curves.easeInOutSine,
          )
          .rotate(
            begin: -0.15,
            end: 0.15,
            duration: 1700.ms,
            curve: Curves.easeInOutSine,
          );
    }

    return SizedBox(
      width: size + 44,
      height: size + 24,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Soft pastel halo behind Inty
          Container(
            width: size * 0.92,
            height: size * 0.92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.isDark
                  ? context.accent.withValues(alpha: 0.12)
                  : context.accentSoft.withValues(alpha: 0.85),
              border: Border.all(
                color: context.accent.withValues(alpha: 0.18),
                width: 2,
              ),
            ),
          ),
          // Grounded shadow oval
          Positioned(
            bottom: 4,
            child: shadow,
          ),
          // Animated Inty PNG
          Positioned(
            top: 4,
            child: mascot,
          ),
          // Twinkling golden star & floating leaf accents
          Positioned(
            top: 10,
            right: 10,
            child: sparkleTop,
          ),
          Positioned(
            bottom: 24,
            left: 8,
            child: sparkleSide,
          ),
        ],
      ),
    );
  }
}

/// Subtle, playful illustrated backdrop with soft organic blobs and a repeating
/// dot-and-leaf pattern that shifts gently per onboarding step.
class _OnboardingBackdropPainter extends CustomPainter {
  const _OnboardingBackdropPainter({
    required this.isDark,
    required this.accent,
    required this.accentLight,
    required this.pageIndex,
  });

  final bool isDark;
  final Color accent;
  final Color accentLight;
  final int pageIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final shift = pageIndex * 24.0;

    // 1. Soft decorative corner blobs
    final topBlobPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.09 : 0.11);
    canvas.drawCircle(
      Offset(size.width * 0.92 - shift, size.height * 0.09),
      size.width * 0.42,
      topBlobPaint,
    );

    final bottomBlobPaint = Paint()
      ..color = AppColors.amber.withValues(alpha: isDark ? 0.06 : 0.10);
    canvas.drawCircle(
      Offset(size.width * 0.08 + shift * 0.8, size.height * 0.86),
      size.width * 0.46,
      bottomBlobPaint,
    );

    final midBlobPaint = Paint()
      ..color = accentLight.withValues(alpha: isDark ? 0.05 : 0.09);
    canvas.drawCircle(
      Offset(size.width * 0.88 - shift * 0.5, size.height * 0.55),
      size.width * 0.24,
      midBlobPaint,
    );

    // 2. Subtle repeating polka-dot & tiny sprout-leaf grid
    const spacing = 46.0;
    final dotPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.07 : 0.09);
    final leafPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.08 : 0.11);

    var row = 0;
    for (double y = 24; y < size.height; y += spacing) {
      final xOffset = (row.isOdd ? spacing * 0.5 : 0.0) - (shift * 0.35);
      var col = 0;
      for (double x = xOffset; x < size.width + spacing; x += spacing) {
        if ((row + col) % 4 == 0) {
          // Tiny angled leaf shape
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(((row + col) % 2 == 0 ? 1 : -1) * math.pi / 5);
          canvas.drawOval(
            const Rect.fromLTWH(-4.5, -2.5, 9, 5),
            leafPaint,
          );
          canvas.restore();
        } else if ((row + col) % 2 == 0) {
          canvas.drawCircle(Offset(x, y), 2.3, dotPaint);
        }
        col++;
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(covariant _OnboardingBackdropPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.accent != accent ||
      oldDelegate.accentLight != accentLight ||
      oldDelegate.pageIndex != pageIndex;
}
