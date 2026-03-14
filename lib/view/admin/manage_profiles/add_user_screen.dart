import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/providers/users_provider.dart';
import '../../../models/profile.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/university_provider.dart';

class AddUserScreen extends ConsumerStatefulWidget {
  const AddUserScreen({super.key});

  @override
  ConsumerState<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends ConsumerState<AddUserScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _uniIdCtrl = TextEditingController();
  final _levelCodeCtrl = TextEditingController();
  final _phoneIdCtrl = TextEditingController();
  final _phoneModelCtrl = TextEditingController();

  UserRole _selectedRole = UserRole.student;
  bool _loading = false;
  bool _showPassword = false;
  bool _showConfirm = false;

  // Step state for animated stepper
  int _currentStep = 0;

  late AnimationController _anim;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0.05, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _uniIdCtrl.dispose();
    _levelCodeCtrl.dispose();
    _phoneIdCtrl.dispose();
    _phoneModelCtrl.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    _anim.reverse().then((_) {
      setState(() => _currentStep = step);
      _anim.forward();
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      _showSnack('Passwords do not match', isError: true);
      return;
    }
    setState(() => _loading = true);
    try {
      final profile = Profile(
        id: '',
        role: _selectedRole,
        email: _emailCtrl.text.trim(),
        firstName: _firstNameCtrl.text.trim().isEmpty
            ? null
            : _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim().isEmpty
            ? null
            : _lastNameCtrl.text.trim(),
        universityId: _uniIdCtrl.text.trim().isEmpty
            ? null
            : _uniIdCtrl.text.trim(),
        levelCode: _levelCodeCtrl.text.trim().isEmpty
            ? null
            : _levelCodeCtrl.text.trim(),
        phoneId: _phoneIdCtrl.text.trim().isEmpty
            ? null
            : _phoneIdCtrl.text.trim(),
        phoneModel: _phoneModelCtrl.text.trim().isEmpty
            ? null
            : _phoneModelCtrl.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await ref
          .read(usersRepositoryProvider)
          .createUser(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
            profile: profile,
          );
      if (mounted) {
        _showSnack('Account created successfully!', isError: false);
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _loading = false);
      _showSnack('Failed: $e', isError: true);
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? kAdminColor : kStudentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: kSurface2,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: kBorder),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: kTextPrimary,
                size: 18,
              ),
            ),
          ),
          title: ShaderMask(
            shaderCallback: (b) => kPrimaryGradient.createShader(b),
            child: const Text(
              'New Account',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
            ),
          ),
        ),
        body: Column(
          children: [
            // Step indicator
            _StepIndicator(
              steps: const ['Credentials', 'Profile', 'Details'],
              currentStep: _currentStep,
            ),

            Expanded(
              child: Form(
                key: _formKey,
                child: SlideTransition(
                  position: _slide,
                  child: FadeTransition(
                    opacity: _anim,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: _buildStep(),
                    ),
                  ),
                ),
              ),
            ),

            // Navigation buttons
            _BottomNav(
              currentStep: _currentStep,
              totalSteps: 3,
              onBack: _currentStep > 0
                  ? () => _goToStep(_currentStep - 1)
                  : null,
              onNext: _currentStep < 2
                  ? () => _goToStep(_currentStep + 1)
                  : null,
              onSubmit: _currentStep == 2 ? _submit : null,
              loading: _loading,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_currentStep) {
      case 0:
        return _CredentialsStep(
          emailCtrl: _emailCtrl,
          passwordCtrl: _passwordCtrl,
          confirmPasswordCtrl: _confirmPasswordCtrl,
          showPassword: _showPassword,
          showConfirm: _showConfirm,
          onTogglePassword: () =>
              setState(() => _showPassword = !_showPassword),
          onToggleConfirm: () => setState(() => _showConfirm = !_showConfirm),
        );
      case 1:
        return _ProfileStep(
          firstNameCtrl: _firstNameCtrl,
          lastNameCtrl: _lastNameCtrl,
          uniIdCtrl: _uniIdCtrl,
          selectedRole: _selectedRole,
          onRoleChanged: (r) => setState(() => _selectedRole = r),
        );
      case 2:
        return _DetailsStep(
          levelCodeCtrl: _levelCodeCtrl,
          phoneIdCtrl: _phoneIdCtrl,
          phoneModelCtrl: _phoneModelCtrl,
        );
      default:
        return const SizedBox();
    }
  }
}

// ─── Step Indicator ───────────────────────────────────────────────────────────
class _StepIndicator extends StatelessWidget {
  final List<String> steps;
  final int currentStep;

  const _StepIndicator({required this.steps, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: steps.asMap().entries.map((e) {
          final idx = e.key;
          final label = e.value;
          final isActive = idx == currentStep;
          final isDone = idx < currentStep;

          return Expanded(
            child: Row(
              children: [
                Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: isActive || isDone ? kPrimaryGradient : null,
                        color: isActive || isDone ? null : kSurface2,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isActive || isDone ? kPrimary : kBorder,
                          width: 1.5,
                        ),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                  color: kPrimary.withOpacity(0.4),
                                  blurRadius: 10,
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
                                      : kTextSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: TextStyle(
                        color: isActive ? kPrimary : kTextSecondary,
                        fontSize: 10,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                if (idx < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 1.5,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        gradient: isDone ? kPrimaryGradient : null,
                        color: isDone ? null : kBorder,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Step Widgets ─────────────────────────────────────────────────────────────
class _CredentialsStep extends StatelessWidget {
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final TextEditingController confirmPasswordCtrl;
  final bool showPassword;
  final bool showConfirm;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirm;

  const _CredentialsStep({
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.confirmPasswordCtrl,
    required this.showPassword,
    required this.showConfirm,
    required this.onTogglePassword,
    required this.onToggleConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Login Credentials'),
        Container(
          decoration: kGlassCard(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AppTextField(
                label: 'Email Address',
                controller: emailCtrl,
                prefixIcon: Icons.email_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v?.isEmpty == true) return 'Email required';
                  if (!v!.contains('@')) return 'Invalid email';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              // Password with toggle
              TextFormField(
                controller: passwordCtrl,
                obscureText: !showPassword,
                // style: const TextStyle(color: kTextPrimary),
                validator: (v) {
                  if (v?.isEmpty == true) return 'Password required';
                  if (v!.length < 6) return 'Minimum 6 characters';
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Password',
                  labelStyle: const TextStyle(
                    color: kTextSecondary,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.lock_rounded,
                    color: kTextSecondary,
                    size: 20,
                  ),
                  suffixIcon: GestureDetector(
                    onTap: onTogglePassword,
                    child: Icon(
                      showPassword
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: kTextSecondary,
                      size: 20,
                    ),
                  ),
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
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: confirmPasswordCtrl,
                obscureText: !showConfirm,
                // style: const TextStyle(color: kTextPrimary),
                validator: (v) {
                  if (v != passwordCtrl.text) return 'Passwords do not match';
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  labelStyle: const TextStyle(
                    color: kTextSecondary,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.lock_outline_rounded,
                    color: kTextSecondary,
                    size: 20,
                  ),
                  suffixIcon: GestureDetector(
                    onTap: onToggleConfirm,
                    child: Icon(
                      showConfirm
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: kTextSecondary,
                      size: 20,
                    ),
                  ),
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
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileStep extends StatelessWidget {
  final TextEditingController firstNameCtrl;
  final TextEditingController lastNameCtrl;
  final TextEditingController uniIdCtrl;
  final UserRole selectedRole;
  final void Function(UserRole) onRoleChanged;

  const _ProfileStep({
    required this.firstNameCtrl,
    required this.lastNameCtrl,
    required this.uniIdCtrl,
    required this.selectedRole,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Personal Information'),
        Container(
          decoration: kGlassCard(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'First Name',
                      controller: firstNameCtrl,
                      prefixIcon: Icons.person_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Last Name',
                      controller: lastNameCtrl,
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'University ID',
                controller: uniIdCtrl,
                prefixIcon: Icons.school_rounded,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeader('Role'),
        Container(
          decoration: kGlassCard(),
          padding: const EdgeInsets.all(8),
          child: Row(
            children: UserRole.values.map((role) {
              final isSelected = selectedRole == role;
              final color = roleColor(role.name);
              return Expanded(
                child: GestureDetector(
                  onTap: () => onRoleChanged(role),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.withOpacity(0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? color.withOpacity(0.5)
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          roleIcon(role.name),
                          color: isSelected ? color : kTextSecondary,
                          size: 24,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          role.name[0].toUpperCase() + role.name.substring(1),
                          style: TextStyle(
                            color: isSelected ? color : kTextSecondary,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DetailsStep extends ConsumerStatefulWidget {
  const _DetailsStep({
    required this.levelCodeCtrl,
    required this.phoneIdCtrl,
    required this.phoneModelCtrl,
  });

  final TextEditingController phoneIdCtrl;

  final TextEditingController phoneModelCtrl;

  final TextEditingController levelCodeCtrl;

  @override
  _DetailsStepState createState() => _DetailsStepState();
}

class _DetailsStepState extends ConsumerState<_DetailsStep> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Academic Details'),
        Container(
          decoration: kGlassCard(),
          padding: const EdgeInsets.only(
            left: 16,
            right: 9,
            top: 16,
            bottom: 16,
          ),
          child: Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Level Code',
                  controller: widget.levelCodeCtrl,
                  prefixIcon: Icons.layers_rounded,
                ),
              ),
              TextButton(
                onPressed: () async {
                  final List<String> codes = await ref.read(
                    allLevelCodesProvider.future,
                  );
                  final selectedCode = await showSelectionDialog(
                    context,
                    codes,
                  );
                  setState(() {
                    widget.levelCodeCtrl.text = selectedCode ?? '';
                  });
                },
                child: const Text('Select'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeader('Device Information (Optional)'),
        Container(
          decoration: kGlassCard(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AppTextField(
                label: 'Phone Model',
                controller: widget.phoneModelCtrl,
                prefixIcon: Icons.phone_android_rounded,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Phone ID',
                controller: widget.phoneIdCtrl,
                prefixIcon: Icons.fingerprint_rounded,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kPrimaryGlow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kPrimary.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_rounded, color: kPrimary, size: 20),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Review all information before submitting. Account creation uses Firebase Authentication.',
                  style: TextStyle(
                    color: kPrimaryLight,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<String?> showSelectionDialog(
    BuildContext context,
    List<String> items,
  ) {
    return showDialog<String>(
      context: context,
      builder: (context) {
        final uni = ref.watch(universitiesProvider);
        return uni.when(
          data: (data) {
            return AlertDialog(
              title: const Text("Pick Level"),
              content: SizedBox(
                width: 600,
                height: 400,
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final uniLevel = getLevelInfo(item, data);
                    return ListTile(
                      title: Text(
                        uniLevel['university'] ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${uniLevel['programme']} - ${uniLevel['level']}',
                        style: TextStyle(color: kTextSecondary, fontSize: 12),
                      ),
                      onTap: () {
                        Navigator.pop(context, item); // return value
                      },
                    );
                  },
                ),
              ),
            );
          },
          error: (e, s) {
            return AlertDialog(
              title: const Text("Error"),
              content: Text(e.toString()),
            );
          },
          loading: () {
            return const AlertDialog(
              title: Text("Loading"),
              content: Text("Please wait..."),
            );
          },
        );
      },
    );
  }
}

// ─── Bottom Navigation ────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final VoidCallback? onSubmit;
  final bool loading;

  const _BottomNav({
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurface,
        border: const Border(top: BorderSide(color: kBorder)),
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            Expanded(
              child: GestureDetector(
                onTap: onBack,
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: kBorder),
                  ),
                  child: const Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back_ios_rounded,
                          color: kTextSecondary,
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Back',
                          style: TextStyle(
                            color: kTextSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: onNext != null
                ? GestureDetector(
                    onTap: onNext,
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: kPrimaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: kPrimary.withOpacity(0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Next',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : GradientButton(
                    label: 'Create Account',
                    icon: Icons.person_add_rounded,
                    onTap: onSubmit,
                    loading: loading,
                  ),
          ),
        ],
      ),
    );
  }
}
