import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
    Locale('si'),
    Locale('ta')
  ];

  /// No description provided for @littleExplorerWorld.
  ///
  /// In en, this message translates to:
  /// **'Little Explorer World'**
  String get littleExplorerWorld;

  /// No description provided for @myHome.
  ///
  /// In en, this message translates to:
  /// **'My Home'**
  String get myHome;

  /// No description provided for @myVillage.
  ///
  /// In en, this message translates to:
  /// **'My Village'**
  String get myVillage;

  /// No description provided for @mySchool.
  ///
  /// In en, this message translates to:
  /// **'My School'**
  String get mySchool;

  /// No description provided for @theMarket.
  ///
  /// In en, this message translates to:
  /// **'The Market'**
  String get theMarket;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appLabel.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get appLabel;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @musicVolumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get musicVolumeLabel;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to sign in again.'**
  String get logoutConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get cancel;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Yes, log out'**
  String get confirmLogout;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account along with all of your children\'s profiles and progress. This cannot be undone. Enter your password to confirm.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @deleteAccountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get deleteAccountPasswordHint;

  /// No description provided for @deleteAccountPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get deleteAccountPasswordRequired;

  /// No description provided for @confirmDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get confirmDeleteAccount;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get deleteAccountSuccess;

  /// No description provided for @goodHabitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Good Habits'**
  String get goodHabitsTitle;

  /// No description provided for @lessonsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} lessons'**
  String lessonsCount(int count);

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct! 🎉'**
  String get correctAnswer;

  /// No description provided for @nextHabit.
  ///
  /// In en, this message translates to:
  /// **'Next habit'**
  String get nextHabit;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}!'**
  String homeGreeting(String name);

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get homeWelcome;

  /// No description provided for @homeQuestion.
  ///
  /// In en, this message translates to:
  /// **'What shall we learn today..??'**
  String get homeQuestion;

  /// No description provided for @menuAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get menuAccount;

  /// No description provided for @menuContentControl.
  ///
  /// In en, this message translates to:
  /// **'Content control'**
  String get menuContentControl;

  /// No description provided for @tileStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Story Book'**
  String get tileStoriesTitle;

  /// No description provided for @tileStoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get tileStoriesSubtitle;

  /// No description provided for @tileLettersTitle.
  ///
  /// In en, this message translates to:
  /// **'Letters'**
  String get tileLettersTitle;

  /// No description provided for @tileLettersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s write'**
  String get tileLettersSubtitle;

  /// No description provided for @tileMathsTitle.
  ///
  /// In en, this message translates to:
  /// **'Maths'**
  String get tileMathsTitle;

  /// No description provided for @tileMathsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get tileMathsSubtitle;

  /// No description provided for @tileHealthyTitle.
  ///
  /// In en, this message translates to:
  /// **'Healthy Life'**
  String get tileHealthyTitle;

  /// No description provided for @tileHealthySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get tileHealthySubtitle;

  /// No description provided for @tileFeelingsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Feelings'**
  String get tileFeelingsTitle;

  /// No description provided for @tileAdventureTitle.
  ///
  /// In en, this message translates to:
  /// **'Adventure'**
  String get tileAdventureTitle;

  /// No description provided for @tileAdventureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get tileAdventureSubtitle;

  /// No description provided for @tileExplorerTitle.
  ///
  /// In en, this message translates to:
  /// **'Little Explorer'**
  String get tileExplorerTitle;

  /// No description provided for @tileExplorerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nature & STEAM'**
  String get tileExplorerSubtitle;

  /// No description provided for @tilePreReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pre-Reading'**
  String get tilePreReadingTitle;

  /// No description provided for @tilePreReadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sounds • Pictures • Stories'**
  String get tilePreReadingSubtitle;

  /// No description provided for @tileFineMotorTitle.
  ///
  /// In en, this message translates to:
  /// **'Fine Motor'**
  String get tileFineMotorTitle;

  /// No description provided for @tileFineMotorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fingers • Lines • Patterns'**
  String get tileFineMotorSubtitle;

  /// No description provided for @tileToysLandTitle.
  ///
  /// In en, this message translates to:
  /// **'Toys Land'**
  String get tileToysLandTitle;

  /// No description provided for @toysLandUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Toys Land is only available on Android devices.'**
  String get toysLandUnavailable;

  /// No description provided for @tileArtWorldTitle.
  ///
  /// In en, this message translates to:
  /// **'Art World'**
  String get tileArtWorldTitle;

  /// No description provided for @tileArZooTitle.
  ///
  /// In en, this message translates to:
  /// **'AR Zoo'**
  String get tileArZooTitle;

  /// No description provided for @tileFestiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Festive'**
  String get tileFestiveTitle;

  /// No description provided for @tileArStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'AR Story'**
  String get tileArStoryTitle;

  /// No description provided for @webExperienceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open this activity. Please try again.'**
  String get webExperienceUnavailable;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @childLabel.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get childLabel;

  /// No description provided for @couldNotLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile.'**
  String get couldNotLoadProfile;

  /// No description provided for @childAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String childAdded(String name);

  /// No description provided for @childRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String childRemoved(String name);

  /// No description provided for @removeChildTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove child?'**
  String get removeChildTitle;

  /// No description provided for @removeChildBody.
  ///
  /// In en, this message translates to:
  /// **'{name} and their progress will be removed.'**
  String removeChildBody(String name);

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @parent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get parent;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back,'**
  String get welcomeBack;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @children.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get children;

  /// No description provided for @contactDetails.
  ///
  /// In en, this message translates to:
  /// **'Contact details'**
  String get contactDetails;

  /// No description provided for @activeChild.
  ///
  /// In en, this message translates to:
  /// **'Active child'**
  String get activeChild;

  /// No description provided for @addChild.
  ///
  /// In en, this message translates to:
  /// **'Add child'**
  String get addChild;

  /// No description provided for @addChildSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new profile'**
  String get addChildSubtitle;

  /// No description provided for @switchChild.
  ///
  /// In en, this message translates to:
  /// **'Switch child'**
  String get switchChild;

  /// No description provided for @switchChildSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the active child'**
  String get switchChildSubtitle;

  /// No description provided for @noChildrenYet.
  ///
  /// In en, this message translates to:
  /// **'No children yet.\nTap \"Add child\" to create one.'**
  String get noChildrenYet;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Girl'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Boy'**
  String get genderMale;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{count} years'**
  String ageYears(int count);

  /// No description provided for @activeBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeBadge;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @chatInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get chatInbox;

  /// No description provided for @chatChatsTab.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chatChatsTab;

  /// No description provided for @chatGroupsTab.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get chatGroupsTab;

  /// No description provided for @chatTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get chatTypeMessage;

  /// No description provided for @chatPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Private Note'**
  String get chatPrivateNote;

  /// No description provided for @chatMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get chatMembers;

  /// No description provided for @chatAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get chatAdmin;

  /// No description provided for @chatPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get chatPin;

  /// No description provided for @chatUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get chatUnpin;

  /// No description provided for @chatCreateGroup.
  ///
  /// In en, this message translates to:
  /// **'Create Group'**
  String get chatCreateGroup;

  /// No description provided for @chatSelectContact.
  ///
  /// In en, this message translates to:
  /// **'Select Contact'**
  String get chatSelectContact;

  /// No description provided for @chatAllContacts.
  ///
  /// In en, this message translates to:
  /// **'All Contacts'**
  String get chatAllContacts;

  /// No description provided for @chatSearchContacts.
  ///
  /// In en, this message translates to:
  /// **'Search Contacts'**
  String get chatSearchContacts;

  /// No description provided for @chatLeaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave Group'**
  String get chatLeaveGroup;

  /// No description provided for @chatDeleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Delete Group'**
  String get chatDeleteGroup;

  /// No description provided for @chatGroupInfo.
  ///
  /// In en, this message translates to:
  /// **'Group Info'**
  String get chatGroupInfo;

  /// No description provided for @chatEditGroup.
  ///
  /// In en, this message translates to:
  /// **'Edit Group'**
  String get chatEditGroup;

  /// No description provided for @chatAddMembers.
  ///
  /// In en, this message translates to:
  /// **'Add Members'**
  String get chatAddMembers;

  /// No description provided for @chatLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave this group?'**
  String get chatLeaveConfirm;

  /// No description provided for @chatDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to permanently delete this group chat?'**
  String get chatDeleteConfirm;

  /// No description provided for @chatRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get chatRemove;

  /// No description provided for @chatSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get chatSave;

  /// No description provided for @chatCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get chatCancel;

  /// No description provided for @chatGroupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get chatGroupName;

  /// No description provided for @chatSelectMembers.
  ///
  /// In en, this message translates to:
  /// **'Select members (1+)'**
  String get chatSelectMembers;

  /// No description provided for @chatCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get chatCreate;

  /// No description provided for @chatNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get chatNotifications;

  /// No description provided for @chatMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get chatMarkRead;

  /// No description provided for @chatGroupCreated.
  ///
  /// In en, this message translates to:
  /// **'Group created successfully'**
  String get chatGroupCreated;

  /// No description provided for @chatNoPinnedGroups.
  ///
  /// In en, this message translates to:
  /// **'No pinned groups'**
  String get chatNoPinnedGroups;

  /// No description provided for @chatPinLimitMsg.
  ///
  /// In en, this message translates to:
  /// **'You can pin up to 3 important groups here.'**
  String get chatPinLimitMsg;

  /// No description provided for @chatReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get chatReceived;

  /// No description provided for @chatSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get chatSent;

  /// No description provided for @chatSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get chatSeen;

  /// No description provided for @chatNewPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'New Private Note'**
  String get chatNewPrivateNote;

  /// No description provided for @chatPrivateMessage.
  ///
  /// In en, this message translates to:
  /// **'Private Message'**
  String get chatPrivateMessage;

  /// No description provided for @chatPrivateTo.
  ///
  /// In en, this message translates to:
  /// **'Private to: '**
  String get chatPrivateTo;

  /// No description provided for @chatSelectPrivateRecipients.
  ///
  /// In en, this message translates to:
  /// **'Select Private Recipients'**
  String get chatSelectPrivateRecipients;

  /// No description provided for @chatPrivateRecipientsHint.
  ///
  /// In en, this message translates to:
  /// **'The message will ONLY be visible to selected members and yourself inside the group chat.'**
  String get chatPrivateRecipientsHint;

  /// No description provided for @chatSendToEveryone.
  ///
  /// In en, this message translates to:
  /// **'Send to Everyone'**
  String get chatSendToEveryone;

  /// No description provided for @chatSetPrivate.
  ///
  /// In en, this message translates to:
  /// **'Set Private ({count})'**
  String chatSetPrivate(int count);

  /// No description provided for @chatVisibleTo.
  ///
  /// In en, this message translates to:
  /// **'Visible to: '**
  String get chatVisibleTo;

  /// No description provided for @chatPinnedMessage.
  ///
  /// In en, this message translates to:
  /// **'Pinned Message'**
  String get chatPinnedMessage;

  /// No description provided for @chatQuietHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiet Hours'**
  String get chatQuietHoursTitle;

  /// No description provided for @chatQuietHoursSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Silence parent notifications at night'**
  String get chatQuietHoursSubtitle;

  /// No description provided for @chatQuietHoursEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable Quiet Hours'**
  String get chatQuietHoursEnable;

  /// No description provided for @chatQuietHoursEnableDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto-reply to parents & silence alerts'**
  String get chatQuietHoursEnableDesc;

  /// No description provided for @chatQuietHoursStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get chatQuietHoursStart;

  /// No description provided for @chatQuietHoursEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get chatQuietHoursEnd;

  /// No description provided for @chatQuietHoursSave.
  ///
  /// In en, this message translates to:
  /// **'Save Quiet Hours'**
  String get chatQuietHoursSave;

  /// No description provided for @chatQuietHoursSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get chatQuietHoursSaving;

  /// No description provided for @chatQuietHoursSaved.
  ///
  /// In en, this message translates to:
  /// **'Quiet Hours saved!'**
  String get chatQuietHoursSaved;

  /// No description provided for @chatQuietHoursFailedSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: {error}'**
  String chatQuietHoursFailedSave(String error);

  /// No description provided for @chatQuietHoursCustomAutoReply.
  ///
  /// In en, this message translates to:
  /// **'Custom Auto-Reply Message'**
  String get chatQuietHoursCustomAutoReply;

  /// No description provided for @chatQuietHoursCustomAutoReplyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. I am currently offline. I will reply to you tomorrow morning.'**
  String get chatQuietHoursCustomAutoReplyHint;

  /// No description provided for @chatQuietHoursTeacherInQh.
  ///
  /// In en, this message translates to:
  /// **'{teacherName} is in Quiet Hours'**
  String chatQuietHoursTeacherInQh(String teacherName);

  /// No description provided for @chatQuietHoursTeacherInQhDesc.
  ///
  /// In en, this message translates to:
  /// **'Your message will be received. An auto-reply will be sent.'**
  String get chatQuietHoursTeacherInQhDesc;

  /// No description provided for @chatAutoReply.
  ///
  /// In en, this message translates to:
  /// **'Auto Reply'**
  String get chatAutoReply;

  /// No description provided for @chatVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'🎤 Voice Message'**
  String get chatVoiceMessage;

  /// No description provided for @chatVoiceTranscription.
  ///
  /// In en, this message translates to:
  /// **'Transcription'**
  String get chatVoiceTranscription;

  /// No description provided for @chatVoiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording...'**
  String get chatVoiceRecording;

  /// No description provided for @chatVoiceSlideToCancel.
  ///
  /// In en, this message translates to:
  /// **'Slide to cancel'**
  String get chatVoiceSlideToCancel;

  /// No description provided for @chatSettingsTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation Settings'**
  String get chatSettingsTranslation;

  /// No description provided for @chatSettingsQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet Hours'**
  String get chatSettingsQuietHours;

  /// No description provided for @chatSettingsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark All as Read'**
  String get chatSettingsMarkAllRead;

  /// No description provided for @chatSettingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Chat Cache'**
  String get chatSettingsClearCache;

  /// No description provided for @chatSettingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get chatSettingsNotifications;

  /// No description provided for @chatSettingsDeleteAllInbox.
  ///
  /// In en, this message translates to:
  /// **'Delete All Inbox Chats'**
  String get chatSettingsDeleteAllInbox;

  /// No description provided for @chatConfirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get chatConfirmDeleteTitle;

  /// No description provided for @chatConfirmDeleteDesc.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this chat?'**
  String get chatConfirmDeleteDesc;

  /// No description provided for @chatConfirmDeleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete All'**
  String get chatConfirmDeleteAllTitle;

  /// No description provided for @chatConfirmDeleteAllDesc.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all your inbox chats? Group chats will not be deleted.'**
  String get chatConfirmDeleteAllDesc;

  /// No description provided for @chatYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get chatYes;

  /// No description provided for @chatNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get chatNo;

  /// No description provided for @chatYesDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Yes, Delete All'**
  String get chatYesDeleteAll;

  /// No description provided for @chatSelectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get chatSelectLanguage;

  /// No description provided for @chatNotificationSound.
  ///
  /// In en, this message translates to:
  /// **'Notification Sound'**
  String get chatNotificationSound;

  /// No description provided for @chatNotificationVibe.
  ///
  /// In en, this message translates to:
  /// **'Notification Vibration'**
  String get chatNotificationVibe;

  /// No description provided for @chatSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get chatSaveChanges;

  /// No description provided for @chatNotificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Control sound and vibration settings'**
  String get chatNotificationDesc;

  /// No description provided for @chatStartChat.
  ///
  /// In en, this message translates to:
  /// **'Start Chat'**
  String get chatStartChat;

  /// No description provided for @chatNewMessageInbox.
  ///
  /// In en, this message translates to:
  /// **'New Message (Inbox)'**
  String get chatNewMessageInbox;

  /// No description provided for @chatStartDirectMessageDesc.
  ///
  /// In en, this message translates to:
  /// **'Start a direct message with a contact'**
  String get chatStartDirectMessageDesc;

  /// No description provided for @chatNewGroupChat.
  ///
  /// In en, this message translates to:
  /// **'New Group Chat'**
  String get chatNewGroupChat;

  /// No description provided for @chatCreateGroupChatDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a group chat room'**
  String get chatCreateGroupChatDesc;

  /// No description provided for @chatNoChatsYet.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get chatNoChatsYet;

  /// No description provided for @chatStartConversationDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap the orange + button below to start a new conversation.'**
  String get chatStartConversationDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id', 'si', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'si':
      return AppLocalizationsSi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
