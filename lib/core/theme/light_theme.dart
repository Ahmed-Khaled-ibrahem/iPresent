import 'package:material_ui/material_ui.dart';

// ─── Brand Colors (shared with dark theme) ───────────────────────────────────
const kPrimary = Color(0xff4C5BD4);
const kPrimaryLight = Color(0xff6E7DE0);
const kPrimaryDark = Color(0xff3545B8);
const kPrimaryGlow = Color(0x1A4C5BD4);

// ─── Light surface palette ────────────────────────────────────────────────────
const kLBg = Color(0xffF4F6FF); // page background — very soft lavender
const kLSurface = Color(0xffFFFFFF); // cards / sheets
const kLSurface2 = Color(0xffEEF0FB); // input fill / alt rows
const kLBorder = Color(0xffDDE0F5); // subtle border
const kLTextPrimary = Color(0xff1A1F3C); // headings
const kLTextSecondary = Color(0xff6B72A0); // captions
const kLTextHint = Color(0xffA8ADCC); // placeholders

// ─── Semantic colors ──────────────────────────────────────────────────────────
const kSuccess = Color(0xff00af46);
const kWarning = Color(0xffD97706);
const kDanger = Color(0xffDC2626);
const kSuccessBg = Color(0xffDCFCE7);
const kWarningBg = Color(0xffFEF3C7);
const kDangerBg = Color(0xffFEE2E2);

// ─── Gradients ────────────────────────────────────────────────────────────────
const kPrimaryGradient = LinearGradient(
  colors: [kPrimary, kPrimaryLight],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const kLCardGradient = LinearGradient(
  colors: [kLSurface, Color(0xffF8F9FF)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const kHeaderGradient = LinearGradient(
  colors: [kPrimary, kPrimaryLight, Color(0xff8B97E8)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// ─── Shadows ──────────────────────────────────────────────────────────────────
List<BoxShadow> kCardShadow = [
  BoxShadow(
    color: const Color(0xff4C5BD4).withValues(alpha: 0.08),
    blurRadius: 20,
    offset: const Offset(0, 6),
  ),
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.04),
    blurRadius: 6,
    offset: const Offset(0, 2),
  ),
];

List<BoxShadow> kElevatedShadow = [
  BoxShadow(
    color: const Color(0xff4C5BD4).withValues(alpha: 0.18),
    blurRadius: 28,
    offset: const Offset(0, 10),
  ),
];

// ─── Decorations ─────────────────────────────────────────────────────────────
BoxDecoration kLCard({double radius = 16, bool elevated = false}) =>
    BoxDecoration(
      color: kLSurface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: kLBorder, width: 1),
      boxShadow: elevated ? kElevatedShadow : kCardShadow,
    );

BoxDecoration kPrimaryContainer({double radius = 14}) => BoxDecoration(
  gradient: kPrimaryGradient,
  borderRadius: BorderRadius.circular(radius),
  boxShadow: [
    BoxShadow(
      color: kPrimary.withValues(alpha: 0.35),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ],
);

// ─── ThemeData ────────────────────────────────────────────────────────────────
ThemeData get lightEditorTheme => ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: kLBg,
  colorSchemeSeed: kPrimary,
  fontFamily: 'Nunito',
  appBarTheme: const AppBarTheme(
    backgroundColor: kLBg,
    elevation: 0,
    foregroundColor: kLTextPrimary,
    titleTextStyle: TextStyle(
      color: kLTextPrimary,
      fontWeight: FontWeight.w800,
      fontSize: 20,
      fontFamily: 'Nunito',
    ),
  ),
);

// ─── Shared Widgets ───────────────────────────────────────────────────────────

/// Gradient primary button
class LGradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;
  final Color? overrideColor;
  final double height;
  final double? width;

  const LGradientButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.loading = false,
    this.overrideColor,
    this.height = 50,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = overrideColor ?? kPrimary;
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: AnimatedOpacity(
        opacity: onTap == null && !loading ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            gradient: overrideColor != null
                ? LinearGradient(
                    colors: [overrideColor!, overrideColor!.withValues(alpha: 0.8)],
                  )
                : kPrimaryGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: baseColor.withValues(alpha: 0.3),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: Colors.white, size: 19),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            letterSpacing: 0.2,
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
}

/// Ghost / outlined button
class LOutlineButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color? color;

  const LOutlineButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? kPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: c, size: 17),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: c,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Light-themed text field
class LTextField extends StatelessWidget {
  final String label;
  final IconData? prefixIcon;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? initialValue;
  final void Function(String)? onChanged;
  final bool enabled;
  final String? hint;

  const LTextField({
    super.key,
    required this.label,
    this.prefixIcon,
    this.controller,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.initialValue,
    this.onChanged,
    this.enabled = true,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      validator: validator,
      enabled: enabled,
      style: const TextStyle(
        color: kLTextPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: kLTextSecondary, fontSize: 13),
        hintStyle: const TextStyle(color: kLTextHint, fontSize: 13),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: kLTextSecondary, size: 19)
            : null,
        filled: true,
        fillColor: enabled ? kLSurface2 : kLBorder,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kLBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kLBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kDanger),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kLBorder),
        ),
      ),
    );
  }
}

/// Section header with left accent bar
class LSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const LSectionHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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
              color: kLTextPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
              letterSpacing: 0.2,
            ),
          ),
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}

/// Pill badge
class LBadge extends StatelessWidget {
  final String label;
  final Color color;

  const LBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// Icon container (for list tiles)
Widget lIconBox(IconData icon, Color color) => Container(
  width: 38,
  height: 38,
  decoration: BoxDecoration(
    color: color.withValues(alpha: 0.1),
    borderRadius: BorderRadius.circular(10),
  ),
  child: Icon(icon, color: color, size: 19),
);

/// Divider
Widget get lDivider =>
    Divider(height: 1, color: kLBorder, indent: 16, endIndent: 16);

/// Snack helper
void showLSnack(BuildContext context, String msg, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: isError ? kDanger : kSuccess,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    ),
  );
}

/// Role UI Helpers
Color roleColor(String? role) {
  switch (role?.toLowerCase()) {
    case 'admin':
      return const Color(0xffDC2626);
    case 'instructor':
      return const Color(0xff7C3AED);
    default:
      return kPrimary;
  }
}

IconData roleIcon(String? role) {
  switch (role?.toLowerCase()) {
    case 'admin':
      return Icons.admin_panel_settings_rounded;
    case 'instructor':
      return Icons.psychology_rounded;
    default:
      return Icons.school_rounded;
  }
}

// /// RTDB Helpers
// Map<String, String> getLevelInfo(String? code, List<University> unis) {
//   if (code == null) return {};
//   final uniCode = code.split('/')[0];
//   final progCode = code.split('/')[1];
//   final levelCode = code.split('/')[2];
//
//   final uni = unis.firstWhere((u) => u.code == uniCode);
//   final prog = uni.programmes.firstWhere((p) => p.code == progCode);
//   final level = prog.levels.firstWhere((l) => l.code == levelCode);
//
//   return {
//     'university': uni.name,
//     'programme': prog.name,
//     'level': level.name,
//   };
//
//   return {'university': 'Unknown', 'programme': 'Unknown', 'level': 'Unknown'};
// }
