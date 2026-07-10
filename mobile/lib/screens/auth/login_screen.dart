import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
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
    } on DioException catch (e) {
      setState(() => _error = e.response?.data?['message']?.toString() ?? 'Connexion impossible.');
    } catch (_) {
      setState(() => _error = 'Connexion impossible.');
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sortir', style: AppText.manrope(size: 30, weight: FontWeight.w800)),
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
    );
  }
}
