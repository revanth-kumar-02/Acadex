import 'package:acadex/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Branded "Class" logo badge + wordmark.
class ClassBrandHeader extends StatelessWidget {
  const ClassBrandHeader({super.key, this.darkBadge = true, this.subtitle});

  final bool darkBadge;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final badgeBg = darkBadge ? AppTheme.forestDark : Colors.white;
    final iconColor = darkBadge ? Colors.white : AppTheme.forestDark;
    final titleColor = darkBadge ? AppTheme.textPrimary : Colors.white;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.menu_book_rounded, color: iconColor, size: 22),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Class',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: titleColor,
                letterSpacing: -0.3,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 13,
                  color: darkBadge
                      ? AppTheme.textSecondary
                      : Colors.white.withValues(alpha: 0.9),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Circular back button matching the Stitch auth header.
class ClassBackButton extends StatelessWidget {
  const ClassBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppTheme.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: const SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            Icons.arrow_back_rounded,
            size: 20,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Labeled form field matching the Stitch auth inputs.
class ClassLabeledField extends StatelessWidget {
  const ClassLabeledField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
    this.onChanged,
    this.autofillHints,
    this.textInputAction,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          onChanged: onChanged,
          autofillHints: autofillHints,
          textInputAction: textInputAction,
          decoration: InputDecoration(hintText: hint, suffixIcon: suffixIcon),
        ),
      ],
    );
  }
}
