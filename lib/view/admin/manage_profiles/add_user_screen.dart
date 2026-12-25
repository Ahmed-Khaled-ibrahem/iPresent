import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/light_theme.dart';
import '../../../../models/profile.dart';
import '../../../../providers/users_provider.dart';
import 'widgets/add_user/credentials_step.dart';
import 'widgets/add_user/details_step.dart';
import 'widgets/add_user/profile_step.dart';
import 'widgets/add_user_bottom_nav.dart';
import 'widgets/add_user_stepper.dart';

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
      if (mounted) {
        setState(() => _currentStep = step);
        _anim.forward();
      }
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      showLSnack(context, 'Passwords do not match', isError: true);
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
        showLSnack(context, 'Account created successfully!');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showLSnack(context, 'Failed: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: kLBg,
          appBar: AppBar(
            backgroundColor: kLSurface,
            elevation: 0,
            leading: Center(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: kLSurface2,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: kLBorder),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: kLTextPrimary,
                    size: 16,
                  ),
                ),
              ),
            ),
            title: const Text(
              'New Account',
              style: TextStyle(
                color: kLTextPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
          body: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: AddUserStepIndicator(
                  steps: const ['Credentials', 'Profile', 'Details'],
                  currentStep: _currentStep,
                ),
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
              AddUserBottomNav(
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
      ),
    );
  }

  Widget _buildStep() {
    switch (_currentStep) {
      case 0:
        return CredentialsStep(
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
        return ProfileStep(
          firstNameCtrl: _firstNameCtrl,
          lastNameCtrl: _lastNameCtrl,
          uniIdCtrl: _uniIdCtrl,
          selectedRole: _selectedRole,
          onRoleChanged: (r) => setState(() => _selectedRole = r),
        );
      case 2:
        return DetailsStep(
          levelCodeCtrl: _levelCodeCtrl,
          phoneIdCtrl: _phoneIdCtrl,
          phoneModelCtrl: _phoneModelCtrl,
        );
      default:
        return const SizedBox();
    }
  }
}
