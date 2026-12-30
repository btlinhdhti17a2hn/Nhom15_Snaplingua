import 'app/data/services/api_service.dart';
import 'package:material_ui/material_ui.dart';

import 'app/modules/auth/login_view.dart';
import 'app/modules/auth/register_view.dart';
import 'app/modules/onboarding/onboarding_view.dart';

void main() {
  runApp(const SnapLinguaApp());
  ApiService.getWords().then(print).catchError(print);
}

class SnapLinguaApp extends StatelessWidget {
  const SnapLinguaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SnapLingua',
      home: Builder(
        builder: (context) => OnboardingView(
          onLogin: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const LoginView()),
          ),
          onRegister: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RegisterView()),
          ),
        ),
      ),
    );
  }
}
