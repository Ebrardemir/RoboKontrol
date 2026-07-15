import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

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
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'RoboControl'**
  String get appTitle;

  /// No description provided for @languageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @sidebarDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get sidebarDashboard;

  /// No description provided for @sidebarHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get sidebarHome;

  /// No description provided for @sidebarRobots.
  ///
  /// In en, this message translates to:
  /// **'My Robots'**
  String get sidebarRobots;

  /// No description provided for @sidebarMap.
  ///
  /// In en, this message translates to:
  /// **'Lidar Map'**
  String get sidebarMap;

  /// No description provided for @sidebarMedia.
  ///
  /// In en, this message translates to:
  /// **'Media Archive'**
  String get sidebarMedia;

  /// No description provided for @sidebarProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get sidebarProfile;

  /// No description provided for @sidebarCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get sidebarCollapse;

  /// No description provided for @sidebarEditPanel.
  ///
  /// In en, this message translates to:
  /// **'Edit Panel'**
  String get sidebarEditPanel;

  /// No description provided for @sidebarEditHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize dashboard items'**
  String get sidebarEditHeaderSubtitle;

  /// No description provided for @sidebarHiddenWidgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden Widgets'**
  String get sidebarHiddenWidgetsTitle;

  /// No description provided for @sidebarHiddenWidgetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Items you hide are listed here and can be added back.'**
  String get sidebarHiddenWidgetsSubtitle;

  /// No description provided for @sidebarHiddenWidgetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no hidden widgets yet.'**
  String get sidebarHiddenWidgetsEmpty;

  /// No description provided for @sidebarRestoreWidget.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get sidebarRestoreWidget;

  /// No description provided for @sidebarLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get sidebarLogout;

  /// No description provided for @sidebarOperatorPanel.
  ///
  /// In en, this message translates to:
  /// **'Operator Panel'**
  String get sidebarOperatorPanel;

  /// No description provided for @headerActiveRobot.
  ///
  /// In en, this message translates to:
  /// **'Active Robot'**
  String get headerActiveRobot;

  /// No description provided for @headerConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get headerConnection;

  /// No description provided for @headerLatency.
  ///
  /// In en, this message translates to:
  /// **'Latency'**
  String get headerLatency;

  /// No description provided for @headerBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get headerBattery;

  /// No description provided for @headerRobotSpeed.
  ///
  /// In en, this message translates to:
  /// **'Robot Speed'**
  String get headerRobotSpeed;

  /// No description provided for @headerLastAction.
  ///
  /// In en, this message translates to:
  /// **'Last Action'**
  String get headerLastAction;

  /// No description provided for @cameraRec.
  ///
  /// In en, this message translates to:
  /// **'REC'**
  String get cameraRec;

  /// No description provided for @cameraSignal.
  ///
  /// In en, this message translates to:
  /// **'Signal 89%'**
  String get cameraSignal;

  /// No description provided for @cameraLoading.
  ///
  /// In en, this message translates to:
  /// **'Connecting to camera...'**
  String get cameraLoading;

  /// No description provided for @cameraOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera is currently offline.'**
  String get cameraOfflineTitle;

  /// No description provided for @cameraOfflineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The stream will appear here when broadcasting starts.'**
  String get cameraOfflineSubtitle;

  /// No description provided for @cameraFullscreenBarrierLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera Full Screen'**
  String get cameraFullscreenBarrierLabel;

  /// No description provided for @cameraModeRgb.
  ///
  /// In en, this message translates to:
  /// **'Live Camera (RGB)'**
  String get cameraModeRgb;

  /// No description provided for @cameraModeThermal.
  ///
  /// In en, this message translates to:
  /// **'Thermal Vision'**
  String get cameraModeThermal;

  /// No description provided for @cameraModeNight.
  ///
  /// In en, this message translates to:
  /// **'Night Vision'**
  String get cameraModeNight;

  /// No description provided for @cameraModeDepth.
  ///
  /// In en, this message translates to:
  /// **'Depth Vision'**
  String get cameraModeDepth;

  /// No description provided for @cameraStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get cameraStatusLive;

  /// No description provided for @cameraStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get cameraStatusConnecting;

  /// No description provided for @cameraStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get cameraStatusOffline;

  /// No description provided for @cameraRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get cameraRetry;

  /// No description provided for @loginOperatorConsole.
  ///
  /// In en, this message translates to:
  /// **'Operator Console'**
  String get loginOperatorConsole;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In to the Control Center'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your operator account to manage your robot connections.'**
  String get loginSubtitle;

  /// No description provided for @loginUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get loginUsernameLabel;

  /// No description provided for @loginUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Username is required.'**
  String get loginUsernameRequired;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get loginPasswordRequired;

  /// No description provided for @loginPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 4 characters.'**
  String get loginPasswordMinLength;

  /// No description provided for @loginSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Signing In'**
  String get loginSubmitting;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Enter Panel'**
  String get loginSubmit;

  /// No description provided for @loginErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed. Check your credentials and try again.'**
  String get loginErrorInvalidCredentials;

  /// No description provided for @loginInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your mobile robot operations from a single screen.'**
  String get loginInfoTitle;

  /// No description provided for @loginInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tablet interface optimized for real-time camera, telemetry, and motion control.'**
  String get loginInfoSubtitle;

  /// No description provided for @loginFeatureMultiCamera.
  ///
  /// In en, this message translates to:
  /// **'Multi-camera stream support'**
  String get loginFeatureMultiCamera;

  /// No description provided for @loginFeatureLowLatencyControl.
  ///
  /// In en, this message translates to:
  /// **'Low-latency joystick commands'**
  String get loginFeatureLowLatencyControl;

  /// No description provided for @loginStatCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get loginStatCamera;

  /// No description provided for @loginStatMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Monitoring'**
  String get loginStatMonitoring;

  /// No description provided for @loginStatControl.
  ///
  /// In en, this message translates to:
  /// **'Control'**
  String get loginStatControl;

  /// No description provided for @controlTitle.
  ///
  /// In en, this message translates to:
  /// **'Joystick Control'**
  String get controlTitle;

  /// No description provided for @controlDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction: {value}'**
  String controlDirection(Object value);

  /// No description provided for @controlConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection: {value}'**
  String controlConnection(Object value);

  /// No description provided for @controlCommandSummary.
  ///
  /// In en, this message translates to:
  /// **'linear: {linear} | angular: {angular}'**
  String controlCommandSummary(Object linear, Object angular);

  /// No description provided for @controlStop.
  ///
  /// In en, this message translates to:
  /// **'STOP'**
  String get controlStop;

  /// No description provided for @controlAck.
  ///
  /// In en, this message translates to:
  /// **'Robot applied → linear: {linear} | angular: {angular}'**
  String controlAck(Object linear, Object angular);

  /// No description provided for @connectionDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get connectionDisconnected;

  /// No description provided for @connectionConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get connectionConnecting;

  /// No description provided for @connectionConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectionConnected;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get connectionError;

  /// No description provided for @controlErrorSocketFailed.
  ///
  /// In en, this message translates to:
  /// **'WebSocket connection could not be established.'**
  String get controlErrorSocketFailed;

  /// No description provided for @controlErrorStopFailed.
  ///
  /// In en, this message translates to:
  /// **'Stop command could not be sent.'**
  String get controlErrorStopFailed;

  /// No description provided for @controlErrorSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Command could not be sent.'**
  String get controlErrorSendFailed;

  /// No description provided for @directionCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get directionCenter;

  /// No description provided for @directionForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get directionForward;

  /// No description provided for @directionBackward.
  ///
  /// In en, this message translates to:
  /// **'Backward'**
  String get directionBackward;

  /// No description provided for @directionRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get directionRight;

  /// No description provided for @directionLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get directionLeft;

  /// No description provided for @directionForwardRight.
  ///
  /// In en, this message translates to:
  /// **'Forward-Right'**
  String get directionForwardRight;

  /// No description provided for @directionForwardLeft.
  ///
  /// In en, this message translates to:
  /// **'Forward-Left'**
  String get directionForwardLeft;

  /// No description provided for @directionBackwardRight.
  ///
  /// In en, this message translates to:
  /// **'Backward-Right'**
  String get directionBackwardRight;

  /// No description provided for @directionBackwardLeft.
  ///
  /// In en, this message translates to:
  /// **'Backward-Left'**
  String get directionBackwardLeft;

  /// No description provided for @actionPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get actionPhoto;

  /// No description provided for @actionVideo.
  ///
  /// In en, this message translates to:
  /// **'Video Recording'**
  String get actionVideo;

  /// No description provided for @actionIrToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle IR'**
  String get actionIrToggle;

  /// No description provided for @homeDataLoadError.
  ///
  /// In en, this message translates to:
  /// **'Home screen data could not be loaded.'**
  String get homeDataLoadError;

  /// No description provided for @robotSelectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Robot Selection'**
  String get robotSelectorTitle;

  /// No description provided for @robotSelectorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the robot you want to connect to before entering the control panel.'**
  String get robotSelectorSubtitle;

  /// No description provided for @robotSelectorLoadError.
  ///
  /// In en, this message translates to:
  /// **'Robot list could not be loaded.'**
  String get robotSelectorLoadError;

  /// No description provided for @robotListTitle.
  ///
  /// In en, this message translates to:
  /// **'My Robots'**
  String get robotListTitle;

  /// No description provided for @robotListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the robot you want to control. Once selected, the home screen opens with that robot\'s information.'**
  String get robotListSubtitle;

  /// No description provided for @robotStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get robotStatusActive;

  /// No description provided for @robotStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get robotStatusReady;

  /// No description provided for @robotStatusMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get robotStatusMaintenance;

  /// No description provided for @robotStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get robotStatusInactive;

  /// No description provided for @robotConnectionStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get robotConnectionStable;

  /// No description provided for @robotConnectionLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get robotConnectionLocal;

  /// No description provided for @robotConnectionLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get robotConnectionLimited;

  /// No description provided for @robotCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge %{value}'**
  String robotCharge(Object value);

  /// No description provided for @robotOpenSelected.
  ///
  /// In en, this message translates to:
  /// **'Active Robot'**
  String get robotOpenSelected;

  /// No description provided for @robotOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open This Robot'**
  String get robotOpenAction;

  /// No description provided for @robotLatency.
  ///
  /// In en, this message translates to:
  /// **'Latency: {value} ms'**
  String robotLatency(Object value);

  /// No description provided for @mapRobotLabel.
  ///
  /// In en, this message translates to:
  /// **'Robot'**
  String get mapRobotLabel;

  /// No description provided for @mapWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for map data…'**
  String get mapWaiting;

  /// No description provided for @mapCameraPreview.
  ///
  /// In en, this message translates to:
  /// **'Camera Preview'**
  String get mapCameraPreview;

  /// No description provided for @mapMarkerObstacle.
  ///
  /// In en, this message translates to:
  /// **'Obstacle'**
  String get mapMarkerObstacle;

  /// No description provided for @mapMarkerTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get mapMarkerTarget;

  /// No description provided for @mapControlsTitle.
  ///
  /// In en, this message translates to:
  /// **'Map Controls'**
  String get mapControlsTitle;

  /// No description provided for @mapClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get mapClear;

  /// No description provided for @mapCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get mapCenter;

  /// No description provided for @mapPosition.
  ///
  /// In en, this message translates to:
  /// **'Position: X {x} | Y {y}'**
  String mapPosition(Object x, Object y);

  /// No description provided for @mapHeading.
  ///
  /// In en, this message translates to:
  /// **'Heading: {value}°'**
  String mapHeading(Object value);

  /// No description provided for @mapObstacleDetection.
  ///
  /// In en, this message translates to:
  /// **'Obstacle Detection'**
  String get mapObstacleDetection;

  /// No description provided for @mapRouteTarget.
  ///
  /// In en, this message translates to:
  /// **'Route Target'**
  String get mapRouteTarget;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get profileTitle;

  /// No description provided for @profileSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance and Language'**
  String get profileSectionAppearance;

  /// No description provided for @profileDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get profileDarkMode;

  /// No description provided for @profileDarkModeOn.
  ///
  /// In en, this message translates to:
  /// **'Dark theme is enabled'**
  String get profileDarkModeOn;

  /// No description provided for @profileLightModeOn.
  ///
  /// In en, this message translates to:
  /// **'Light theme is active'**
  String get profileLightModeOn;

  /// No description provided for @profileLanguageSelection.
  ///
  /// In en, this message translates to:
  /// **'Language Selection'**
  String get profileLanguageSelection;

  /// No description provided for @profileInterfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get profileInterfaceLanguage;

  /// No description provided for @profileSectionRobotManagement.
  ///
  /// In en, this message translates to:
  /// **'Robot Management'**
  String get profileSectionRobotManagement;

  /// No description provided for @profileActiveRobot.
  ///
  /// In en, this message translates to:
  /// **'Active: {name}'**
  String profileActiveRobot(Object name);

  /// No description provided for @profileSavedRobots.
  ///
  /// In en, this message translates to:
  /// **'Saved: {count}'**
  String profileSavedRobots(Object count);

  /// No description provided for @profileRobotToDelete.
  ///
  /// In en, this message translates to:
  /// **'Robot to Delete'**
  String get profileRobotToDelete;

  /// No description provided for @profileDeleteSelectedRobot.
  ///
  /// In en, this message translates to:
  /// **'Delete Selected Robot'**
  String get profileDeleteSelectedRobot;

  /// No description provided for @profileDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete robot?'**
  String get profileDeleteConfirmTitle;

  /// No description provided for @profileDeleteConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from the list.'**
  String profileDeleteConfirmContent(Object name);

  /// No description provided for @profileRobotToDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Robot to Deactivate'**
  String get profileRobotToDeactivate;

  /// No description provided for @profileDeactivateSelectedRobot.
  ///
  /// In en, this message translates to:
  /// **'Deactivate Selected Robot'**
  String get profileDeactivateSelectedRobot;

  /// No description provided for @profileDeactivateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate robot?'**
  String get profileDeactivateConfirmTitle;

  /// No description provided for @profileDeactivateConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deactivated. It stays in the list and can be selected again later.'**
  String profileDeactivateConfirmContent(Object name);

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get commonDeactivate;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get commonSaving;

  /// No description provided for @commonResetDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to Default'**
  String get commonResetDefault;

  /// No description provided for @dashboardSectionStatusCards.
  ///
  /// In en, this message translates to:
  /// **'Status Cards'**
  String get dashboardSectionStatusCards;

  /// No description provided for @dashboardSectionMapTopCards.
  ///
  /// In en, this message translates to:
  /// **'Map Top Cards'**
  String get dashboardSectionMapTopCards;

  /// No description provided for @dashboardSectionCameraButtons.
  ///
  /// In en, this message translates to:
  /// **'Camera Buttons'**
  String get dashboardSectionCameraButtons;

  /// No description provided for @dashboardSectionQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get dashboardSectionQuickActions;

  /// No description provided for @dashboardSectionMainArea.
  ///
  /// In en, this message translates to:
  /// **'Main Area'**
  String get dashboardSectionMainArea;

  /// No description provided for @dashboardSectionSidePanel.
  ///
  /// In en, this message translates to:
  /// **'Side Panel'**
  String get dashboardSectionSidePanel;

  /// No description provided for @dashboardSwapCameraJoystick.
  ///
  /// In en, this message translates to:
  /// **'Swap camera and joystick positions'**
  String get dashboardSwapCameraJoystick;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @dashboardRobotStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Robot Status'**
  String get dashboardRobotStatusTitle;

  /// No description provided for @dashboardConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection & Performance'**
  String get dashboardConnectionTitle;

  /// No description provided for @dashboardBatterySystemTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery & System'**
  String get dashboardBatterySystemTitle;

  /// No description provided for @dashboardCameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Camera'**
  String get dashboardCameraTitle;

  /// No description provided for @dashboardMapTitle.
  ///
  /// In en, this message translates to:
  /// **'LiDAR / Map'**
  String get dashboardMapTitle;

  /// No description provided for @dashboardSensorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sensor Status'**
  String get dashboardSensorsTitle;

  /// No description provided for @dashboardMotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Motion Status'**
  String get dashboardMotionTitle;

  /// No description provided for @dashboardDetectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Detections'**
  String get dashboardDetectionTitle;

  /// No description provided for @dashboardStatusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get dashboardStatusOnline;

  /// No description provided for @dashboardStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get dashboardStatusOffline;

  /// No description provided for @dashboardConnectionActive.
  ///
  /// In en, this message translates to:
  /// **'Active connection'**
  String get dashboardConnectionActive;

  /// No description provided for @dashboardConnectionInactive.
  ///
  /// In en, this message translates to:
  /// **'No active connection'**
  String get dashboardConnectionInactive;

  /// No description provided for @dashboardLastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last update'**
  String get dashboardLastUpdate;

  /// No description provided for @dashboardSecondsAgo.
  ///
  /// In en, this message translates to:
  /// **'{value}s ago'**
  String dashboardSecondsAgo(Object value);

  /// No description provided for @dashboardActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get dashboardActive;

  /// No description provided for @dashboardInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get dashboardInactive;

  /// No description provided for @dashboardStreamLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera Stream'**
  String get dashboardStreamLabel;

  /// No description provided for @dashboardFpsLabel.
  ///
  /// In en, this message translates to:
  /// **'FPS'**
  String get dashboardFpsLabel;

  /// No description provided for @dashboardPerformanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get dashboardPerformanceLabel;

  /// No description provided for @dashboardImuTitle.
  ///
  /// In en, this message translates to:
  /// **'IMU (Inertial Unit)'**
  String get dashboardImuTitle;

  /// No description provided for @dashboardImuAngularVelocity.
  ///
  /// In en, this message translates to:
  /// **'Angular Velocity'**
  String get dashboardImuAngularVelocity;

  /// No description provided for @dashboardImuAcceleration.
  ///
  /// In en, this message translates to:
  /// **'Acceleration'**
  String get dashboardImuAcceleration;

  /// No description provided for @dashboardImuOrientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation (R/P/Y)'**
  String get dashboardImuOrientation;

  /// No description provided for @dashboardImuUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No IMU data'**
  String get dashboardImuUnavailable;

  /// No description provided for @dashboardTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get dashboardTemperature;

  /// No description provided for @dashboardPowerStatus.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get dashboardPowerStatus;

  /// No description provided for @dashboardPowerCharging.
  ///
  /// In en, this message translates to:
  /// **'Charging'**
  String get dashboardPowerCharging;

  /// No description provided for @dashboardPowerDischarging.
  ///
  /// In en, this message translates to:
  /// **'Discharging'**
  String get dashboardPowerDischarging;

  /// No description provided for @dashboardHealthNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get dashboardHealthNormal;

  /// No description provided for @dashboardHealthWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get dashboardHealthWarning;

  /// No description provided for @dashboardHealthCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get dashboardHealthCritical;

  /// No description provided for @dashboardCameraRgb.
  ///
  /// In en, this message translates to:
  /// **'RGB'**
  String get dashboardCameraRgb;

  /// No description provided for @dashboardCameraDepth.
  ///
  /// In en, this message translates to:
  /// **'Depth'**
  String get dashboardCameraDepth;

  /// No description provided for @dashboardCameraNight.
  ///
  /// In en, this message translates to:
  /// **'Night Vision'**
  String get dashboardCameraNight;

  /// No description provided for @dashboardCameraThermal.
  ///
  /// In en, this message translates to:
  /// **'Thermal'**
  String get dashboardCameraThermal;

  /// No description provided for @dashboardCameraPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Live preview will appear here'**
  String get dashboardCameraPlaceholder;

  /// No description provided for @dashboardStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Start Recording'**
  String get dashboardStartRecording;

  /// No description provided for @dashboardStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop Recording'**
  String get dashboardStopRecording;

  /// No description provided for @dashboardSensorLidar.
  ///
  /// In en, this message translates to:
  /// **'LiDAR'**
  String get dashboardSensorLidar;

  /// No description provided for @dashboardSensorRgb.
  ///
  /// In en, this message translates to:
  /// **'RGB Camera'**
  String get dashboardSensorRgb;

  /// No description provided for @dashboardSensorDepth.
  ///
  /// In en, this message translates to:
  /// **'Depth Camera'**
  String get dashboardSensorDepth;

  /// No description provided for @dashboardSensorNight.
  ///
  /// In en, this message translates to:
  /// **'Night Vision Camera'**
  String get dashboardSensorNight;

  /// No description provided for @dashboardSensorThermal.
  ///
  /// In en, this message translates to:
  /// **'Thermal Camera'**
  String get dashboardSensorThermal;

  /// No description provided for @dashboardSensorBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get dashboardSensorBattery;

  /// No description provided for @dashboardSensorTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get dashboardSensorTemperature;

  /// No description provided for @dashboardSensorEncoder.
  ///
  /// In en, this message translates to:
  /// **'Encoder'**
  String get dashboardSensorEncoder;

  /// No description provided for @dashboardSensorSpeed.
  ///
  /// In en, this message translates to:
  /// **'Robot Speed'**
  String get dashboardSensorSpeed;

  /// No description provided for @dashboardSensorPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get dashboardSensorPosition;

  /// No description provided for @dashboardSensorWheel.
  ///
  /// In en, this message translates to:
  /// **'Wheel Rotation'**
  String get dashboardSensorWheel;

  /// No description provided for @dashboardSensorHeading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get dashboardSensorHeading;

  /// No description provided for @dashboardSensorStateOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get dashboardSensorStateOnline;

  /// No description provided for @dashboardSensorStateOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get dashboardSensorStateOffline;

  /// No description provided for @dashboardSensorStateWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get dashboardSensorStateWarning;

  /// No description provided for @dashboardLinearSpeed.
  ///
  /// In en, this message translates to:
  /// **'Linear Speed'**
  String get dashboardLinearSpeed;

  /// No description provided for @dashboardAngularSpeed.
  ///
  /// In en, this message translates to:
  /// **'Angular Speed'**
  String get dashboardAngularSpeed;

  /// No description provided for @dashboardCurrentCommand.
  ///
  /// In en, this message translates to:
  /// **'Current Command'**
  String get dashboardCurrentCommand;

  /// No description provided for @dashboardLastCommand.
  ///
  /// In en, this message translates to:
  /// **'Last Command'**
  String get dashboardLastCommand;

  /// No description provided for @dashboardFacing.
  ///
  /// In en, this message translates to:
  /// **'Facing'**
  String get dashboardFacing;

  /// No description provided for @dashboardDetectionDoor.
  ///
  /// In en, this message translates to:
  /// **'Door'**
  String get dashboardDetectionDoor;

  /// No description provided for @dashboardDetectionObstacle.
  ///
  /// In en, this message translates to:
  /// **'Obstacle'**
  String get dashboardDetectionObstacle;

  /// No description provided for @dashboardDetectionChair.
  ///
  /// In en, this message translates to:
  /// **'Chair'**
  String get dashboardDetectionChair;

  /// No description provided for @dashboardDetectionPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get dashboardDetectionPerson;

  /// No description provided for @dashboardDetectionStairs.
  ///
  /// In en, this message translates to:
  /// **'Stairs'**
  String get dashboardDetectionStairs;

  /// No description provided for @dashboardDetectionDetected.
  ///
  /// In en, this message translates to:
  /// **'{label} detected'**
  String dashboardDetectionDetected(Object label);

  /// No description provided for @dashboardConfidenceLabel.
  ///
  /// In en, this message translates to:
  /// **'confidence'**
  String get dashboardConfidenceLabel;

  /// No description provided for @profileOperatorUser.
  ///
  /// In en, this message translates to:
  /// **'Operator User'**
  String get profileOperatorUser;

  /// No description provided for @profileActiveRobotLabel.
  ///
  /// In en, this message translates to:
  /// **'Active robot: {name}'**
  String profileActiveRobotLabel(Object name);

  /// No description provided for @mediaArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Media Archive'**
  String get mediaArchiveTitle;

  /// No description provided for @mediaArchiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Photos and videos recorded on the robot.'**
  String get mediaArchiveSubtitle;

  /// No description provided for @mediaRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get mediaRefresh;

  /// No description provided for @mediaFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All Archive'**
  String get mediaFilterAll;

  /// No description provided for @mediaFilterPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get mediaFilterPhotos;

  /// No description provided for @mediaFilterVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get mediaFilterVideos;

  /// No description provided for @mediaTypePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get mediaTypePhoto;

  /// No description provided for @mediaTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get mediaTypeVideo;

  /// No description provided for @mediaEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No media saved yet'**
  String get mediaEmptyTitle;

  /// No description provided for @mediaEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Photos and videos you capture will be listed here.'**
  String get mediaEmptySubtitle;

  /// No description provided for @mediaLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Media could not be loaded'**
  String get mediaLoadErrorTitle;

  /// No description provided for @mediaPreviewBarrierLabel.
  ///
  /// In en, this message translates to:
  /// **'Media Preview'**
  String get mediaPreviewBarrierLabel;

  /// No description provided for @mediaVideoError.
  ///
  /// In en, this message translates to:
  /// **'Video could not be played.'**
  String get mediaVideoError;

  /// No description provided for @captureSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo saved'**
  String get captureSavedTitle;

  /// No description provided for @captureFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Capture could not be completed'**
  String get captureFailedTitle;

  /// No description provided for @captureSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Added to the archive.'**
  String get captureSavedMessage;

  /// No description provided for @captureInProgress.
  ///
  /// In en, this message translates to:
  /// **'Capturing photo…'**
  String get captureInProgress;

  /// No description provided for @captureErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timed out while reaching the robot.'**
  String get captureErrorTimeout;

  /// No description provided for @captureErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The robot could not take the photo.'**
  String get captureErrorServer;

  /// No description provided for @captureErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the robot. Check the connection.'**
  String get captureErrorNetwork;

  /// No description provided for @recordStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording started'**
  String get recordStartedTitle;

  /// No description provided for @recordStartedMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap Video again to stop.'**
  String get recordStartedMessage;

  /// No description provided for @recordSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Video saved'**
  String get recordSavedTitle;

  /// No description provided for @recordError.
  ///
  /// In en, this message translates to:
  /// **'Recording failed'**
  String get recordError;

  /// No description provided for @recordStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting recording…'**
  String get recordStarting;

  /// No description provided for @recordStopping.
  ///
  /// In en, this message translates to:
  /// **'Saving video…'**
  String get recordStopping;

  /// No description provided for @recordingHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Video to stop'**
  String get recordingHint;

  /// No description provided for @dashboardLayoutLoadError.
  ///
  /// In en, this message translates to:
  /// **'Dashboard settings could not be loaded. Using the default layout.'**
  String get dashboardLayoutLoadError;

  /// No description provided for @mapSwapCameraControl.
  ///
  /// In en, this message translates to:
  /// **'Swap camera and control column'**
  String get mapSwapCameraControl;

  /// No description provided for @mapSwapTopBottom.
  ///
  /// In en, this message translates to:
  /// **'Swap top and bottom sections'**
  String get mapSwapTopBottom;

  /// No description provided for @mapSwapLidarCamera.
  ///
  /// In en, this message translates to:
  /// **'Swap LiDAR and camera view'**
  String get mapSwapLidarCamera;

  /// No description provided for @adminPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Panel'**
  String get adminPanelTitle;

  /// No description provided for @adminSidebarAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get adminSidebarAdmin;

  /// No description provided for @adminNavOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminNavOverview;

  /// No description provided for @adminNavRobots.
  ///
  /// In en, this message translates to:
  /// **'Robots'**
  String get adminNavRobots;

  /// No description provided for @adminNavUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminNavUsers;

  /// No description provided for @adminNavAssignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get adminNavAssignments;

  /// No description provided for @adminOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminOverviewTitle;

  /// No description provided for @adminOverviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet and user summary'**
  String get adminOverviewSubtitle;

  /// No description provided for @adminStatUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminStatUsers;

  /// No description provided for @adminStatRobots.
  ///
  /// In en, this message translates to:
  /// **'Robots'**
  String get adminStatRobots;

  /// No description provided for @adminStatAssignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get adminStatAssignments;

  /// No description provided for @adminStatOnline.
  ///
  /// In en, this message translates to:
  /// **'Online Robots'**
  String get adminStatOnline;

  /// No description provided for @adminUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get adminUsersTitle;

  /// No description provided for @adminUsersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add operators and administrators, manage access'**
  String get adminUsersSubtitle;

  /// No description provided for @adminUsersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No users yet.'**
  String get adminUsersEmpty;

  /// No description provided for @adminAddUser.
  ///
  /// In en, this message translates to:
  /// **'Add User'**
  String get adminAddUser;

  /// No description provided for @adminFieldUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get adminFieldUsername;

  /// No description provided for @adminFieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get adminFieldPassword;

  /// No description provided for @adminFieldRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get adminFieldRole;

  /// No description provided for @adminRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get adminRoleAdmin;

  /// No description provided for @adminRoleOperator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get adminRoleOperator;

  /// No description provided for @adminUserActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminUserActive;

  /// No description provided for @adminUserInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get adminUserInactive;

  /// No description provided for @adminRobotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Robot Management'**
  String get adminRobotsTitle;

  /// No description provided for @adminRobotsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add robots, edit addresses, disable'**
  String get adminRobotsSubtitle;

  /// No description provided for @adminRobotsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No robots yet.'**
  String get adminRobotsEmpty;

  /// No description provided for @adminAddRobot.
  ///
  /// In en, this message translates to:
  /// **'Add Robot'**
  String get adminAddRobot;

  /// No description provided for @adminFieldRobotId.
  ///
  /// In en, this message translates to:
  /// **'Robot ID (e.g. robot_1)'**
  String get adminFieldRobotId;

  /// No description provided for @adminFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get adminFieldName;

  /// No description provided for @adminFieldHost.
  ///
  /// In en, this message translates to:
  /// **'Address (IP)'**
  String get adminFieldHost;

  /// No description provided for @adminFieldPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get adminFieldPort;

  /// No description provided for @adminRobotOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get adminRobotOnline;

  /// No description provided for @adminRobotOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get adminRobotOffline;

  /// No description provided for @adminRobotDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get adminRobotDisable;

  /// No description provided for @adminRobotEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get adminRobotEnable;

  /// No description provided for @adminAssignmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assignment Management'**
  String get adminAssignmentsTitle;

  /// No description provided for @adminAssignmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assign robots to operators'**
  String get adminAssignmentsSubtitle;

  /// No description provided for @adminAssignmentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No assignments yet.'**
  String get adminAssignmentsEmpty;

  /// No description provided for @adminAddAssignment.
  ///
  /// In en, this message translates to:
  /// **'Add Assignment'**
  String get adminAddAssignment;

  /// No description provided for @adminSelectUser.
  ///
  /// In en, this message translates to:
  /// **'Select operator'**
  String get adminSelectUser;

  /// No description provided for @adminSelectRobot.
  ///
  /// In en, this message translates to:
  /// **'Select robot'**
  String get adminSelectRobot;

  /// No description provided for @adminActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get adminActionDelete;

  /// No description provided for @adminActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get adminActionEdit;

  /// No description provided for @adminActionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get adminActionCancel;

  /// No description provided for @adminActionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get adminActionSave;

  /// No description provided for @adminActionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get adminActionAdd;

  /// No description provided for @adminLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load data. Check your connection.'**
  String get adminLoadError;

  /// No description provided for @adminSaveError.
  ///
  /// In en, this message translates to:
  /// **'Operation failed.'**
  String get adminSaveError;

  /// No description provided for @adminSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get adminSaveSuccess;

  /// No description provided for @adminFeatureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This feature is not available in the backend yet.'**
  String get adminFeatureUnavailable;

  /// No description provided for @adminConfirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get adminConfirmDeleteTitle;

  /// No description provided for @adminConfirmDeleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete this user?'**
  String get adminConfirmDeleteUser;

  /// No description provided for @adminConfirmDeleteRobot.
  ///
  /// In en, this message translates to:
  /// **'Delete this robot?'**
  String get adminConfirmDeleteRobot;

  /// No description provided for @adminConfirmDeleteAssignment.
  ///
  /// In en, this message translates to:
  /// **'Remove this assignment?'**
  String get adminConfirmDeleteAssignment;

  /// No description provided for @adminValidationRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get adminValidationRequired;

  /// No description provided for @adminUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get adminUnassigned;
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
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
