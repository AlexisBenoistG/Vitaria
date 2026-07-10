import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (_password.text.length < 8) {
      setState(() => _error = 'Le mot de passe doit contenir au moins 8 caractères.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<AppState>().signup(
            email: _email.text.trim(),
            password: _password.text,
            name: _name.text.trim(),
          );
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } on DioException catch (e) {
      setState(() => _error = e.response?.data?['message']?.toString() ?? 'Inscription impossible.');
    } catch (_) {
      setState(() => _error = 'Inscription impossible.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.background, elevation: 0, foregroundColor: AppColors.ink),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Créer un compte', style: AppText.manrope(size: 26, weight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                'Rejoins Sortir pour recevoir des idées de sorties personnalisées.',
                style: TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.inkAlpha(0.6)),
              ),
              const SizedBox(height: 28),
              AppTextField(controller: _name, placeholder: 'Prénom'),
              const SizedBox(height: 12),
              AppTextField(controller: _email, placeholder: 'Email', keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              AppTextField(controller: _password, placeholder: 'Mot de passe (8 caractères min.)', obscureText: true),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13.5)),
              ],
              const SizedBox(height: 20),
              PrimaryButton(label: 'Créer mon compte', onPressed: _submit, loading: _loading),
            ],
          ),
        ),
      ),
    );
  }
}
