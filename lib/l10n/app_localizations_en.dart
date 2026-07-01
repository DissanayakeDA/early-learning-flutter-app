// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get littleExplorerWorld => 'Little Explorer World';

  @override
  String get myHome => 'My Home';

  @override
  String get myVillage => 'My Village';

  @override
  String get mySchool => 'My School';

  @override
  String get theMarket => 'The Market';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appLabel => 'App';

  @override
  String get versionLabel => 'Version';

  @override
  String get languageLabel => 'Language';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmBody => 'You\'ll need to sign in again.';

  @override
  String get cancel => 'No';

  @override
  String get confirmLogout => 'Yes, log out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirmTitle => 'Delete account?';

  @override
  String get deleteAccountConfirmBody =>
      'This permanently deletes your account along with all of your children\'s profiles and progress. This cannot be undone. Enter your password to confirm.';

  @override
  String get deleteAccountPasswordHint => 'Your password';

  @override
  String get deleteAccountPasswordRequired => 'Please enter your password.';

  @override
  String get confirmDeleteAccount => 'Delete forever';

  @override
  String get deleteAccountSuccess => 'Your account has been deleted.';

  @override
  String get goodHabitsTitle => 'Good Habits';

  @override
  String lessonsCount(int count) {
    return '$count lessons';
  }

  @override
  String get correctAnswer => 'Correct! 🎉';

  @override
  String get nextHabit => 'Next habit';

  @override
  String get startOver => 'Start over';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name!';
  }

  @override
  String get homeWelcome => 'Welcome!';

  @override
  String get homeQuestion => 'What shall we learn today..??';

  @override
  String get menuAccount => 'Account';

  @override
  String get menuContentControl => 'Content control';

  @override
  String get tileStoriesTitle => 'Story Book';

  @override
  String get tileStoriesSubtitle => 'Stories';

  @override
  String get tileLettersTitle => 'Letters';

  @override
  String get tileLettersSubtitle => 'Let\'s write';

  @override
  String get tileMathsTitle => 'Maths';

  @override
  String get tileMathsSubtitle => 'Numbers';

  @override
  String get tileHealthyTitle => 'Healthy Life';

  @override
  String get tileHealthySubtitle => 'Play';

  @override
  String get tileFeelingsTitle => 'My Feelings';

  @override
  String get tileAdventureTitle => 'Adventure';

  @override
  String get tileAdventureSubtitle => 'World';

  @override
  String get tileExplorerTitle => 'Little Explorer';

  @override
  String get tileExplorerSubtitle => 'Nature & STEAM';

  @override
  String get tilePreReadingTitle => 'Pre-Reading';

  @override
  String get tilePreReadingSubtitle => 'Sounds • Pictures • Stories';

  @override
  String get tileFineMotorTitle => 'Fine Motor';

  @override
  String get tileFineMotorSubtitle => 'Fingers • Lines • Patterns';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get refresh => 'Refresh';

  @override
  String get childLabel => 'Child';

  @override
  String get couldNotLoadProfile => 'Could not load your profile.';

  @override
  String childAdded(String name) {
    return '$name added';
  }

  @override
  String childRemoved(String name) {
    return '$name removed';
  }

  @override
  String get removeChildTitle => 'Remove child?';

  @override
  String removeChildBody(String name) {
    return '$name and their progress will be removed.';
  }

  @override
  String get cancelButton => 'Cancel';

  @override
  String get remove => 'Remove';

  @override
  String get parent => 'Parent';

  @override
  String get welcomeBack => 'Welcome back,';

  @override
  String get overview => 'Overview';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get children => 'Children';

  @override
  String get contactDetails => 'Contact details';

  @override
  String get activeChild => 'Active child';

  @override
  String get addChild => 'Add child';

  @override
  String get addChildSubtitle => 'Create a new profile';

  @override
  String get switchChild => 'Switch child';

  @override
  String get switchChildSubtitle => 'Choose the active child';

  @override
  String get noChildrenYet =>
      'No children yet.\nTap \"Add child\" to create one.';

  @override
  String get genderFemale => 'Girl';

  @override
  String get genderMale => 'Boy';

  @override
  String ageYears(int count) {
    return '$count years';
  }

  @override
  String get activeBadge => 'Active';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get retry => 'Retry';
}
