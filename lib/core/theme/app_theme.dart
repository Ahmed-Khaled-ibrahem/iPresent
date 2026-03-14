import 'package:flutter/material.dart';

// ─── Brand Colors ─────────────────────────────────────────────────────────────
const kPrimary = Color(0xFF5864D8);
const kPrimaryLight = Color(0xFF5B5BD6);
const kPrimaryDark = Color(0xFF3F3FBF);
const kPrimaryGlow = Color(0x334C5BD4);

const kBg = Color(0xff0F1117);
const kSurface = Color(0xff181C2A);
const kSurface2 = Color(0xff1E2236);
const kBorder = Color(0xff2A2F4A);
const kTextPrimary = Color(0xffEEF0FF);
const kTextSecondary = Color(0xff8890B5);
// Role badge color
const kStudentColor = Color(0xff2eba87);
const kInstructorColor = Color(0xffcc9000);
const kAdminColor = Color(0xffF87171);


// ─── Gradients ────────────────────────────────────────────────────────────────
const kPrimaryGradient = LinearGradient(
  colors: [kPrimary, kPrimaryLight],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const kCardGradient = LinearGradient(
  colors: [kSurface, kSurface2],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// ─── Reusable decorations ────────────────────────────────────────────────────
BoxDecoration kGlassCard({double radius = 16}) => BoxDecoration(
  gradient: kCardGradient.withOpacity(0.2),
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: kBorder, width: 1),
);

// ─── Role helpers ─────────────────────────────────────────────────────────────
Color roleColor(String role) {
  switch (role) {
    case 'student':
      return kStudentColor;
    case 'instructor':
      return kInstructorColor;
    case 'admin':
      return kAdminColor;
    default:
      return kTextSecondary;
  }
}

IconData roleIcon(String role) {
  switch (role) {
    case 'student':
      return Icons.school_rounded;
    case 'instructor':
      return Icons.cast_for_education_rounded;
    case 'admin':
      return Icons.admin_panel_settings_rounded;
    default:
      return Icons.person_rounded;
  }
}

// ─── Gradient Button ─────────────────────────────────────────────────────────
class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;
  final Color? color;

  const GradientButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.loading = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 52,
        decoration: BoxDecoration(
          gradient: color != null
              ? LinearGradient(colors: [color!, color!.withOpacity(0.8)])
              : kPrimaryGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: (color ?? kPrimary).withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ─── Styled TextFormField ─────────────────────────────────────────────────────
class AppTextField extends StatelessWidget {
  final String label;
  final IconData? prefixIcon;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLines;
  final String? initialValue;
  final void Function(String)? onChanged;

  const AppTextField({
    super.key,
    required this.label,
    this.prefixIcon,
    this.controller,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.initialValue,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      validator: validator,

      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kTextSecondary, fontSize: 14),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: kTextSecondary, size: 20)
            : null,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kAdminColor),
        ),
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
              gradient: kPrimaryGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
