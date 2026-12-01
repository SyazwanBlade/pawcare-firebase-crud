import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import '../widgets/paw_background.dart';
import 'register_screen.dart';
import 'services_screen.dart';

/// Page 3: Login.
class LoginScreen extends StatefulWidget {
  final String? initialEmail;
  const LoginScreen({super.key, this.initialEmail});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService.instance.login(_email.text, _password.text);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ServicesScreen()),
        (_) => false,
      );
    } catch (e) {
      if (mounted) showSnack(context, AuthService.messageFor(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final emailError = Validators.email(_email.text);
    if (emailError != null) {
      showSnack(context, 'Enter your email above first, then tap "Forgot password?"',
          error: true);
      return;
    }
    try {
      await AuthService.instance.sendPasswordReset(_email.text);
      if (mounted) {
        showSnack(context, 'Password reset link sent to ${_email.text.trim()}');
      }
    } catch (e) {
      if (mounted) showSnack(context, AuthService.messageFor(e), error: true);
    }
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
                  const Center(child: IconBubble(icon: Icons.pets)),
                  const SizedBox(height: 18),
                  Text('Welcome back!',
                      textAlign: TextAlign.center,
                      style: text.headlineMedium),
                  const SizedBox(height: 6),
                  Text('Log in to look after your pet services.',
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
                          textInputAction: TextInputAction.done,
                          onSubmitted: _submit,
                          validator: (v) => Validators.required(v, 'Password'),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _forgotPassword,
                            child: const Text('Forgot password?'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        LoadingButton(
                          label: 'Login',
                          icon: Icons.login_rounded,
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
                      Text("New to PawCare?", style: text.bodyMedium),
                      TextButton(
                        onPressed: () => Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen())),
                        child: const Text('Create an account'),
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
