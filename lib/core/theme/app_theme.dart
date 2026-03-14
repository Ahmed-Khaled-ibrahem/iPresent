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

class AppColors {
  AppColors._();

  static const primary = Color(0xFF4C5BD4);
  static const primaryLight = Color(0xFFEEF0FB);
  static const background = Color(0xFFF2F2F7);
  static const surface = Colors.white;

  static const textPrimary = Color(0xFF1C1C1E);
  static const textSecondary = Color(0xFF636366);
  static const textHint = Color(0xFF8E8E93);

  static const divider = Color(0xFFF2F2F7);

  static const green = Color(0xFF2ECC71);
  static const greenLight = Color(0xFFE9F7EF);
  static const greenBorder = Color(0xFFC0DDC9);
  static const greenText = Color(0xFF1D9E75);

  static const orange = Color(0xFFF39C12);
  static const orangeLight = Color(0xFFFFF8E6);
  static const orangeBorder = Color(0xFFF9D77A);
  static const orangeText = Color(0xFFB45309);

  static const red = Color(0xFFE74C3C);
  static const redLight = Color(0xFFFEEDED);
  static const redBorder = Color(0xFFF5B8B8);
  static const redText = Color(0xFFC0392B);

  static const amber = Color(0xFFE07B18);
  static const amberLight = Color(0xFFFFF3E8);
  static const amberBorder = Color(0xFFFAD4A6);

  static const grey = Color(0xFFC7C7CC);
  static const greyLight = Color(0xFFF9F9F9);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorSchemeSeed: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: '.SF Pro Display',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w500,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textHint,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      showSelectedLabels: false,
      showUnselectedLabels: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: EdgeInsets.zero,
    ),
  );
}
