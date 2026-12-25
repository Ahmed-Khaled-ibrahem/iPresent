import 'package:material_ui/material_ui.dart';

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

// GradientButton, AppTextField, and SectionHeader have been moved to lib/core/widgets/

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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
    ),
  );
}
