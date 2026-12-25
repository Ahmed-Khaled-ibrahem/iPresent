import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/light_theme.dart';

class AddUserBottomNav extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final VoidCallback? onSubmit;
  final bool loading;

  const AddUserBottomNav({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
    required this.onNext,
    required this.onSubmit,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: kLSurface,
        border: Border(top: BorderSide(color: kLBorder.withValues(alpha: 0.5))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            Expanded(
              flex: 1,
              child: LOutlineButton(
                label: 'Back',
                onTap: onBack,
                color: kLTextSecondary,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: LGradientButton(
              label: currentStep == totalSteps - 1
                  ? 'Create Account'
                  : 'Continue',
              onTap: currentStep == totalSteps - 1 ? onSubmit : onNext,
              loading: loading,
              icon: currentStep == totalSteps - 1
                  ? Icons.person_add_rounded
                  : Icons.arrow_forward_rounded,
            ),
          ),
        ],
      ),
    );
  }
}
