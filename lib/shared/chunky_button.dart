import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sprout/core/theme.dart';

/// Visual style presets for [ChunkyButton].
enum ChunkyButtonVariant {
  primary,
  amber,
  danger,
  sky,
  outline,
}

/// Duolingo-style chunky 3D button with 16px rounded corners, a solid 4px
/// darker bottom border, press-down animation, and tactile haptic feedback.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ChunkyButtonVariant.primary,
    this.icon,
    this.fullWidth = true,
    this.height = 54,
    this.fontSize = 16,
    this.backgroundColor,
    this.shadowColor,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final ChunkyButtonVariant variant;
  final IconData? icon;
  final bool fullWidth;
  final double height;
  final double fontSize;
  final Color? backgroundColor;
  final Color? shadowColor;
  final Color? foregroundColor;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  static const double _depth = 4.0;
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null;

  void _handleTapDown(TapDownDetails _) {
    if (!_isEnabled) return;
    setState(() => _isPressed = true);
    HapticFeedback.lightImpact();
  }

  void _handleTapUp(TapUpDetails _) {
    if (!_isEnabled) return;
    setState(() => _isPressed = false);
  }

  void _handleTapCancel() {
    if (!_isEnabled) return;
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = _resolveColors(context);
    final isDown = _isPressed && _isEnabled;

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: _isEnabled
            ? () {
                HapticFeedback.mediumImpact();
                widget.onPressed?.call();
              }
            : null,
        child: SizedBox(
          width: widget.fullWidth ? double.infinity : null,
          height: widget.height + _depth,
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 70),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(
              top: isDown ? _depth : 0,
              bottom: isDown ? 0 : _depth,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 70),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: colors.bg,
                borderRadius: BorderRadius.circular(16),
                border: colors.borderColor != null
                    ? Border.all(color: colors.borderColor!, width: 2)
                    : null,
                boxShadow: isDown
                    ? const []
                    : [
                        BoxShadow(
                          color: colors.shadow,
                          offset: const Offset(0, _depth),
                          blurRadius: 0,
                          spreadRadius: 0,
                        ),
                      ],
              ),
              child: Row(
                mainAxisSize:
                    widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, color: colors.fg, size: 22),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.fg,
                        fontSize: widget.fontSize,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  _ButtonPalette _resolveColors(BuildContext context) {
    if (!_isEnabled) {
      return _ButtonPalette(
        bg: context.isDark ? AppColors.darkBorder : AppColors.locked,
        shadow: context.isDark
            ? const Color(0xFF203039)
            : AppColors.lockedShadow,
        fg: context.mutedText,
      );
    }

    if (widget.backgroundColor != null) {
      return _ButtonPalette(
        bg: widget.backgroundColor!,
        shadow: widget.shadowColor ?? AppColors.primaryShadow,
        fg: widget.foregroundColor ?? Colors.white,
      );
    }

    return switch (widget.variant) {
      ChunkyButtonVariant.primary => const _ButtonPalette(
          bg: AppColors.primary,
          shadow: AppColors.primaryShadow,
          fg: Colors.white,
        ),
      ChunkyButtonVariant.amber => const _ButtonPalette(
          bg: AppColors.amber,
          shadow: AppColors.amberShadow,
          fg: AppColors.textPrimary,
        ),
      ChunkyButtonVariant.danger => const _ButtonPalette(
          bg: AppColors.error,
          shadow: AppColors.errorShadow,
          fg: Colors.white,
        ),
      ChunkyButtonVariant.sky => const _ButtonPalette(
          bg: AppColors.sky,
          shadow: AppColors.skyShadow,
          fg: Colors.white,
        ),
      ChunkyButtonVariant.outline => _ButtonPalette(
          bg: context.cardSurface,
          shadow: context.cardBorder,
          fg: Theme.of(context).colorScheme.onSurface,
          borderColor: context.cardBorder,
        ),
    };
  }
}

class _ButtonPalette {
  const _ButtonPalette({
    required this.bg,
    required this.shadow,
    required this.fg,
    this.borderColor,
  });

  final Color bg;
  final Color shadow;
  final Color fg;
  final Color? borderColor;
}
