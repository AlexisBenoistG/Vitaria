import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/error_messages.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/responsive_form.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<AppState>().login(email: _email.text.trim(), password: _password.text);
    } catch (e) {
      setState(() => _error = describeError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<AppState>().loginWithGoogle();
    } catch (e) {
      setState(() => _error = describeError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: ResponsiveFormWidth(
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Vytaria', style: AppText.manrope(size: 30, weight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                'Connecte-toi pour découvrir des sorties près de chez toi.',
                style: TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.inkAlpha(0.6)),
              ),
              const SizedBox(height: 32),
              AppTextField(controller: _email, placeholder: 'Email', keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              AppTextField(controller: _password, placeholder: 'Mot de passe', obscureText: true),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13.5)),
              ],
              const SizedBox(height: 20),
              PrimaryButton(label: 'Se connecter', onPressed: _submit, loading: _loading),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(child: Divider(color: AppColors.inkBorderSoft)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('ou', style: TextStyle(color: AppColors.inkAlpha(0.5), fontSize: 13)),
                  ),
                  const Expanded(child: Divider(color: AppColors.inkBorderSoft)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: Colors.white,
                  borderRadius: AppRadius.lgAll,
                  child: InkWell(
                    borderRadius: AppRadius.lgAll,
                    onTap: _loading ? null : _submitGoogle,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.lgAll,
                        border: Border.all(color: AppColors.inkBorderSoft),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: Text(
                          'Continuer avec Google',
                          style: AppText.manrope(size: 15, weight: FontWeight.w700, color: AppColors.ink),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignupScreen())),
                  child: Text(
                    "Pas encore de compte ? Créer un compte",
                    style: TextStyle(color: AppColors.inkAlpha(0.7), fontSize: 13.5),
                  ),
                ),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
