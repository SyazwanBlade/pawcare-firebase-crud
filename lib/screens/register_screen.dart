import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import '../widgets/paw_background.dart';
import 'login_screen.dart';

/// Page 2: New Account (registration).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  int _strength = 0;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.register(_email.text, _password.text);
      if (!mounted) return;
      showSnack(context, 'Account created! Please log in.');
      _goToLogin(prefillEmail: _email.text.trim());
    } catch (e) {
      if (mounted) showSnack(context, AuthService.messageFor(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _goToLogin({String? prefillEmail}) {
    Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => LoginScreen(initialEmail: prefillEmail)));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(),
      body: PawBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: ResponsiveCenter(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: IconBubble(
                      icon: Icons.person_add_alt_1_rounded,
                      color: AppColors.peach,
                      background: AppColors.peachLight,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Join the pack',
                      textAlign: TextAlign.center,
                      style: text.headlineMedium),
                  const SizedBox(height: 6),
                  Text('Create your PawCare account to start managing services.',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium
                          ?.copyWith(color: AppColors.inkSoft)),
                  const SizedBox(height: 28),
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: Validators.email,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.mail_outline),
                          ),
                        ),
                        const SizedBox(height: 16),
                        PasswordField(
                          controller: _password,
                          validator: Validators.password,
                          onChanged: (v) => setState(() =>
                              _strength = Validators.passwordStrength(v)),
                        ),
                        const SizedBox(height: 10),
                        _StrengthMeter(strength: _strength),
                        const SizedBox(height: 16),
                        PasswordField(
                          controller: _confirm,
                          label: 'Confirm Password',
                          textInputAction: TextInputAction.done,
                          onSubmitted: _submit,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Please confirm your password';
                            }
                            if (v != _password.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        LoadingButton(
                          label: 'Create Account',
                          icon: Icons.pets,
                          loading: _loading,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Already have an account?', style: text.bodyMedium),
                      TextButton(
                        onPressed: _goToLogin,
                        child: const Text('Log in'),
                      ),
                    ],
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

class _StrengthMeter extends StatelessWidget {
  final int strength;
  const _StrengthMeter({required this.strength});

  static const _labels = ['', 'Weak', 'Fair', 'Good', 'Strong'];
  static const _colors = [
    AppColors.lavenderLight,
    AppColors.error,
    AppColors.butter,
    AppColors.sky,
    AppColors.success,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 1; i <= 4; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 6,
              decoration: BoxDecoration(
                color: i <= strength ? _colors[strength] : AppColors.lavenderLight,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          if (i < 4) const SizedBox(width: 6),
        ],
        const SizedBox(width: 12),
        SizedBox(
          width: 52,
          child: Text(
            _labels[strength],
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: strength == 0 ? AppColors.inkSoft : _colors[strength]),
          ),
        ),
      ],
    );
  }
}
