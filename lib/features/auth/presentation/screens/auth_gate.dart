import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../home/home_screen.dart';
import '../../data/models/auth_models.dart';
import '../../data/services/auth_service.dart';
import 'login_screen.dart';

/// Decides the first screen the user sees:
///   * a valid stored session → straight into the [HomeScreen]
///   * otherwise → the [LoginScreen]
///
/// After a successful login/registration we route into the app; this keeps all
/// session logic in one place so the rest of the app stays auth-agnostic.
///
/// Orientation: the app as a whole is landscape-locked (see `main.dart`), but
/// the sign-in / sign-up forms are far easier to use in portrait, so this gate
/// switches to portrait while the auth flow is on screen and restores landscape
/// the moment the user enters the home screen.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _authService = AuthService();

  bool _checking = true;
  AuthUser? _user;

  @override
  void initState() {
    super.initState();
    // Default to portrait — most launches land on the login screen.
    _setOrientation(portrait: true);
    _restoreSession();
  }

  void _setOrientation({required bool portrait}) {
    SystemChrome.setPreferredOrientations(
      portrait
          ? const [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]
          : const [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ],
    );
  }

  Future<void> _restoreSession() async {
    final user = await _authService.me();
    if (!mounted) return;

    if (user != null) {
      // Already signed in → skip straight into the landscape app.
      _setOrientation(portrait: false);
      setState(() {
        _user = user;
        _checking = false;
      });
      return;
    }

    setState(() => _checking = false);
    await _showLogin();
  }

  Future<void> _showLogin() async {
    final result = await Navigator.of(context).push<AuthResult>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => LoginScreen(authService: _authService),
      ),
    );
    if (result != null && mounted) {
      // Entering the app — flip back to the landscape experience.
      _setOrientation(portrait: false);
      setState(() => _user = result.user);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFF3D6),
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(Color(0xFF0D8B6F)),
          ),
        ),
      );
    }

    if (_user == null) {
      // Login is shown as a route on top; this is the backdrop behind it.
      return const Scaffold(backgroundColor: Color(0xFFFFF3D6));
    }

    return const HomeScreen();
  }
}
