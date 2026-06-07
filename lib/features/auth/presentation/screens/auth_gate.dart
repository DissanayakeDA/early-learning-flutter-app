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
/// Orientation: the sign-in / sign-up forms and the home screen are both
/// portrait, so the gate keeps portrait throughout the auth flow. Individual
/// activity screens flip to landscape themselves when they need it.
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
      // Already signed in → straight into the portrait home screen.
      _setOrientation(portrait: true);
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
      // Entering the app — the home screen is portrait too.
      _setOrientation(portrait: true);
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

    return HomeScreen(childName: _greetingName(_user!));
  }

  /// The name to greet on the home screen: the first child's nickname if set,
  /// otherwise their name. Empty when the account has no child profiles.
  String _greetingName(AuthUser user) {
    if (user.children.isEmpty) return '';
    final child = user.children.first;
    final nickname = child.nickname?.trim() ?? '';
    return nickname.isNotEmpty ? nickname : child.name.trim();
  }
}
