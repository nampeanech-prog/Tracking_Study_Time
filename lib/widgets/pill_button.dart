import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A full-width rounded button with a press animation and a loading state.
///
/// Pass [borderColor] for an outlined button; otherwise it is filled.
class PillButton extends StatefulWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background,
    this.foreground,
    this.borderColor,
    this.icon,
    this.loading = false,
    this.height = 56,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final Color? background;
  final Color? foreground;
  final Color? borderColor;
  final IconData? icon;
  final bool loading;
  final double height;

  @override
  State<PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<PillButton> {
  bool _down = false;

  void _setDown(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.background ?? context.cs.primary;
    final fg = widget.foreground ?? context.cs.onPrimary;
    final outlined = widget.borderColor != null;
    final textColor = outlined ? (widget.foreground ?? context.cs.primary) : fg;

    final content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: widget.loading
          ? SizedBox(
              key: const ValueKey('loading'),
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: textColor,
              ),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 22),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: context.tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
    );

    final enabled = widget.onPressed != null;
    void handlePress() {
      if (!widget.loading) widget.onPressed!();
    }

    final Widget button = outlined
        ? OutlinedButton(
            onPressed: enabled ? handlePress : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: textColor,
              side: BorderSide(color: widget.borderColor!, width: 1.2),
              shape: const StadiumBorder(),
            ),
            child: content,
          )
        : ElevatedButton(
            onPressed: enabled ? handlePress : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: bg,
              foregroundColor: fg,
              disabledBackgroundColor: bg.withValues(alpha: 0.35),
              disabledForegroundColor: fg.withValues(alpha: 0.7),
              elevation: 0,
              shape: const StadiumBorder(),
            ),
            child: content,
          );

    return Listener(
      onPointerDown: (_) => _setDown(true),
      onPointerUp: (_) => _setDown(false),
      onPointerCancel: (_) => _setDown(false),
      child: AnimatedScale(
        scale: _down && enabled ? 0.97 : 1,
        duration: const Duration(milliseconds: 90),
        child: SizedBox(
          width: double.infinity,
          height: widget.height,
          child: button,
        ),
      ),
    );
  }
}
