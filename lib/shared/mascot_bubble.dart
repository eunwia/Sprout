import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sprout/core/theme.dart';

/// Displays Inty the sprout mascot with a gentle entrance bounce alongside a
/// chunky Duolingo-style speech bubble.
class MascotBubble extends StatelessWidget {
  const MascotBubble({
    super.key,
    required this.assetPath,
    required this.message,
    this.title,
    this.mascotSize = 76,
    this.trailing,
    this.bubbleColor,
  });

  final String assetPath;
  final String message;
  final String? title;
  final double mascotSize;
  final Widget? trailing;
  final Color? bubbleColor;

  @override
  Widget build(BuildContext context) {
    final surface = bubbleColor ?? context.cardSurface;
    final border = context.cardBorder;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          assetPath,
          width: mascotSize,
          height: mascotSize,
          fit: BoxFit.contain,
        )
            .animate()
            .scale(
              begin: const Offset(0.85, 0.85),
              end: const Offset(1.0, 1.0),
              duration: 420.ms,
              curve: Curves.elasticOut,
            )
            .fadeIn(duration: 240.ms),
        const SizedBox(width: 10),
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null) ...[
                      Text(
                        title!,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            height: 1.35,
                          ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(height: 8),
                      trailing!,
                    ],
                  ],
                ),
              ),
              Positioned(
                left: -8,
                top: 22,
                child: CustomPaint(
                  size: const Size(10, 16),
                  painter: _BubblePointerPainter(
                    fillColor: surface,
                    borderColor: border,
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(duration: 260.ms).slideX(
                begin: 0.05,
                end: 0,
                duration: 260.ms,
                curve: Curves.easeOut,
              ),
        ),
      ],
    );
  }
}

class _BubblePointerPainter extends CustomPainter {
  _BubblePointerPainter({
    required this.fillColor,
    required this.borderColor,
  });

  final Color fillColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final fillPath = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, size.height / 2)
      ..lineTo(size.width, size.height)
      ..close();

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    final strokePath = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, size.height / 2)
      ..lineTo(size.width, size.height);

    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(strokePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _BubblePointerPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor;
}
