import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/onboarding/onboarding_interests_screen.dart';
import 'screens/home/home_shell.dart';
import 'widgets/notifications/app_notification.dart';
import 'widgets/notifications/notification_overlay.dart';
import 'widgets/primary_button.dart';

void main() {
  runApp(const VytariaApp());
}

class VytariaApp extends StatelessWidget {
  const VytariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppNotifier()),
        ChangeNotifierProxyProvider<AppNotifier, AppState>(
          create: (context) => AppState(context.read<AppNotifier>())..bootstrap(),
          // AppNotifier is created once and never swapped, so the proxied
          // AppState instance never needs to be rebuilt — just keep it.
          update: (context, notifier, previous) => previous!,
        ),
      ],
      child: Builder(
        builder: (context) {
          return MaterialApp(
            title: 'Vytaria',
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            home: const AuthGate(),
            builder: (context, child) {
              return NotificationOverlay(notifier: context.watch<AppNotifier>(), child: child!);
            },
          );
        },
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    switch (state.status) {
      case AuthStatus.unknown:
        return const _SplashScreen();
      case AuthStatus.signedOut:
        return const LoginScreen();
      case AuthStatus.bootstrapFailed:
        return const _BootstrapErrorScreen();
      case AuthStatus.signedIn:
        return state.onboardingCompleted ? const HomeShell() : const OnboardingInterestsScreen();
    }
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

/// Shown when a stored session couldn't be verified because of a
/// network/server issue (see [AuthStatus.bootstrapFailed]) — offers a retry
/// instead of silently dropping the user back to the login form.
class _BootstrapErrorScreen extends StatefulWidget {
  const _BootstrapErrorScreen();

  @override
  State<_BootstrapErrorScreen> createState() => _BootstrapErrorScreenState();
}

class _BootstrapErrorScreenState extends State<_BootstrapErrorScreen> {
  bool _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    await context.read<AppState>().bootstrap();
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded, size: 40, color: AppColors.inkAlpha(0.4)),
              const SizedBox(height: 16),
              Text('Connexion impossible', style: AppText.manrope(size: 18, weight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                "On n'arrive pas à joindre le serveur. Vérifie ta connexion et réessaie.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.inkAlpha(0.6)),
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Réessayer', onPressed: _retry, loading: _retrying),
            ],
          ),
        ),
      ),
    );
  }
}
