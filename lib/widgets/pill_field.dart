import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A labelled, rounded text field used on the sign in / sign up screens.
/// Set [isPassword] to get a built-in show/hide toggle.
class PillField extends StatefulWidget {
  const PillField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
    this.focusNode,
    this.prefixIcon,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;
  final IconData? prefixIcon;
  final TextCapitalization textCapitalization;

  @override
  State<PillField> createState() => _PillFieldState();
}

class _PillFieldState extends State<PillField> {
  bool _hide = true;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;
    final borderColor = context.isDark ? Colors.white38 : AppColors.navy;

    OutlineInputBorder border(Color color, [double width = 1.2]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(34),
          borderSide: BorderSide(color: color, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            widget.label,
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          obscureText: widget.isPassword && _hide,
          enableSuggestions: !widget.isPassword,
          autocorrect: !widget.isPassword,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          autofillHints: widget.autofillHints,
          validator: widget.validator,
          onFieldSubmitted: widget.onSubmitted,
          style: tt.bodyLarge,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: tt.bodyLarge?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.4),
            ),
            prefixIcon: widget.prefixIcon == null
                ? null
                : Icon(widget.prefixIcon, color: cs.onSurface.withValues(alpha: 0.6)),
            suffixIcon: widget.isPassword
                ? IconButton(
                    tooltip: _hide ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _hide
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                    onPressed: () => setState(() => _hide = !_hide),
                  )
                : null,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
            border: border(borderColor),
            enabledBorder: border(borderColor),
            focusedBorder: border(cs.primary, 2),
            errorBorder: border(cs.error),
            focusedErrorBorder: border(cs.error, 2),
          ),
        ),
      ],
    );
  }
}
