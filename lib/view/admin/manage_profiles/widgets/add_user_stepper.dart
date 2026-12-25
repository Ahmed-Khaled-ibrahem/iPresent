import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/light_theme.dart';

class AddUserStepIndicator extends StatelessWidget {
  final List<String> steps;
  final int currentStep;

  const AddUserStepIndicator({
    super.key,
    required this.steps,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: kLSurface,
        border: Border(bottom: BorderSide(color: kLBorder.withValues(alpha: 0.5))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: steps.asMap().entries.map((e) {
          final idx = e.key;
          final label = e.value;
          final isActive = idx == currentStep;
          final isDone = idx < currentStep;
          return Row(
            children: [
              Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      gradient: isActive || isDone ? kPrimaryGradient : null,
                      color: isActive || isDone ? null : kLSurface2,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive || isDone ? kPrimary : kLBorder,
                        width: 1.5,
                      ),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: kPrimary.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: isDone
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 16,
                            )
                          : Text(
                              '${idx + 1}',
                              style: TextStyle(
                                color: isActive
                                    ? Colors.white
                                    : kLTextSecondary.withValues(alpha: 0.7),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: isActive ? kPrimary : kLTextSecondary,
                      fontSize: 10,
                      fontWeight: isActive
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
              if (idx < steps.length - 1)
                Container(
                  height: 2,
                  width: 40,
                  margin: const EdgeInsets.only(
                    bottom: 18,
                    left: 8,
                    right: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: isDone ? kPrimaryGradient : null,
                    color: isDone ? null : kLBorder,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
