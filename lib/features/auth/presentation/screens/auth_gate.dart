import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/assets/asset_preload_store.dart';
import '../../../../core/assets/asset_preloader.dart';
import '../../../../core/widgets/initial_asset_download_screen.dart';
import '../../../../features/numeracy/widgets/math_bg_music.dart';
import '../../../admin/admin_dashboard_screen.dart';
import '../../../home/home_screen.dart';
import '../../../institute_admin/institute_admin_dashboard_screen.dart';
import '../../../teacher/teacher_dashboard_screen.dart';
import '../../../onboarding/language_select_screen.dart';
import '../../../onboarding/onboarding_screen.dart';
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

  /// For a parent, whether this device has finished the one-time whole-app
  /// asset download. `false` routes to [InitialAssetDownloadScreen] before the
  /// home screen. Always `true` for staff accounts (they skip the gate).
  bool _assetsReady = true;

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
      // Already signed in → into the app (home, or the asset download gate the
      // first time on this device), with the app-wide background music running.
      await _enterAsUser(user);
      return;
    }

    setState(() => _checking = false);

    // First launch: pick a language, then walk a new parent through the intro
    // before the login form. Both are skipped once onboarding is done.
    if (!await OnboardingScreen.hasSeen()) {
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LanguageSelectScreen()),
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
      if (!mounted) return;
    }

    await _showLogin();
  }

  Future<void> _showLogin() async {
    // No music on the auth screens; this also silences it after a logout,
    // since logging out lands on a fresh AuthGate that ends up here.
    unawaited(MathBgMusic.stop());
    final result = await Navigator.of(context).push<AuthResult>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => LoginScreen(authService: _authService),
      ),
    );
    if (result != null && mounted) {
      // Entering the app — the home screen is portrait too. Login succeeded,
      // so kick off the app-wide background music.
      await _enterAsUser(result.user);
    }
  }

  /// Common entry once a user is authenticated: portrait + music, then for a
  /// parent decide whether the one-time whole-app asset download still needs to
  /// run on this device (and otherwise re-index the cache so offline works).
  Future<void> _enterAsUser(AuthUser user) async {
    _setOrientation(portrait: true);
    unawaited(MathBgMusic.start());

    var assetsReady = true;
    if (_isParent(user)) {
      assetsReady = await AssetPreloadStore.isDone();
      if (assetsReady) {
        // Returning user who already downloaded everything: re-point AppAssets
        // at the on-disk cache in the background so media plays locally/offline.
        unawaited(_rehydrateAssetIndex());
      }
    }
    if (!mounted) return;
    setState(() {
      _user = user;
      _assetsReady = assetsReady;
      _checking = false;
    });
  }

  /// Non-staff accounts land in the kids' app and get the asset download gate.
  bool _isParent(AuthUser user) =>
      user.role != 'SUPER_ADMIN' &&
      user.role != 'INSTITUTE_ADMIN' &&
      user.role != 'TEACHER';

  Future<void> _rehydrateAssetIndex() async {
    final paths = await AssetPreloadStore.readSavedManifest();
    if (paths != null) await AssetPreloader.rehydrateFromCache(paths);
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

    // Route by role: staff accounts land on their dashboards; parents go into
    // the kids' app (the home screen resolves the active child itself, so it
    // stays correct after the parent switches children).
    switch (_user!.role) {
      case 'SUPER_ADMIN':
        return const AdminDashboardScreen();
      case 'INSTITUTE_ADMIN':
        return const InstituteAdminDashboardScreen();
      case 'TEACHER':
        return const TeacherDashboardScreen();
      default:
        // First time on this device: download the whole app's assets with an
        // animated percentage before the home screen (register → download →
        // home). Once done it's remembered, so returning users skip straight in.
        if (!_assetsReady) {
          return InitialAssetDownloadScreen(
            onDone: () => setState(() => _assetsReady = true),
          );
        }
        return const HomeScreen();
    }
  }
}
