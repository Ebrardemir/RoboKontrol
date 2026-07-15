// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RoboControl';

  @override
  String get languageTurkish => 'Turkish';

  @override
  String get languageEnglish => 'English';

  @override
  String get sidebarDashboard => 'Dashboard';

  @override
  String get sidebarHome => 'Home';

  @override
  String get sidebarRobots => 'My Robots';

  @override
  String get sidebarMap => 'Lidar Map';

  @override
  String get sidebarMedia => 'Media Archive';

  @override
  String get sidebarProfile => 'My Profile';

  @override
  String get sidebarCollapse => 'Collapse';

  @override
  String get sidebarEditPanel => 'Edit Panel';

  @override
  String get sidebarEditHeaderSubtitle => 'Customize dashboard items';

  @override
  String get sidebarHiddenWidgetsTitle => 'Hidden Widgets';

  @override
  String get sidebarHiddenWidgetsSubtitle =>
      'Items you hide are listed here and can be added back.';

  @override
  String get sidebarHiddenWidgetsEmpty => 'There are no hidden widgets yet.';

  @override
  String get sidebarRestoreWidget => 'Restore';

  @override
  String get sidebarLogout => 'Log Out';

  @override
  String get sidebarOperatorPanel => 'Operator Panel';

  @override
  String get headerActiveRobot => 'Active Robot';

  @override
  String get headerConnection => 'Connection';

  @override
  String get headerLatency => 'Latency';

  @override
  String get headerBattery => 'Battery';

  @override
  String get headerRobotSpeed => 'Robot Speed';

  @override
  String get headerLastAction => 'Last Action';

  @override
  String get cameraRec => 'REC';

  @override
  String get cameraSignal => 'Signal 89%';

  @override
  String get cameraLoading => 'Connecting to camera...';

  @override
  String get cameraOfflineTitle => 'Camera is currently offline.';

  @override
  String get cameraOfflineSubtitle =>
      'The stream will appear here when broadcasting starts.';

  @override
  String get cameraFullscreenBarrierLabel => 'Camera Full Screen';

  @override
  String get cameraModeRgb => 'Live Camera (RGB)';

  @override
  String get cameraModeThermal => 'Thermal Vision';

  @override
  String get cameraModeNight => 'Night Vision';

  @override
  String get cameraModeDepth => 'Depth Vision';

  @override
  String get cameraStatusLive => 'Live';

  @override
  String get cameraStatusConnecting => 'Connecting';

  @override
  String get cameraStatusOffline => 'Offline';

  @override
  String get cameraRetry => 'Retry';

  @override
  String get loginOperatorConsole => 'Operator Console';

  @override
  String get loginTitle => 'Sign In to the Control Center';

  @override
  String get loginSubtitle =>
      'Sign in with your operator account to manage your robot connections.';

  @override
  String get loginUsernameLabel => 'Username';

  @override
  String get loginUsernameRequired => 'Username is required.';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordRequired => 'Password is required.';

  @override
  String get loginPasswordMinLength =>
      'Password must be at least 4 characters.';

  @override
  String get loginSubmitting => 'Signing In';

  @override
  String get loginSubmit => 'Enter Panel';

  @override
  String get loginErrorInvalidCredentials =>
      'Sign in failed. Check your credentials and try again.';

  @override
  String get loginInfoTitle =>
      'Manage your mobile robot operations from a single screen.';

  @override
  String get loginInfoSubtitle =>
      'Tablet interface optimized for real-time camera, telemetry, and motion control.';

  @override
  String get loginFeatureMultiCamera => 'Multi-camera stream support';

  @override
  String get loginFeatureLowLatencyControl => 'Low-latency joystick commands';

  @override
  String get loginStatCamera => 'Camera';

  @override
  String get loginStatMonitoring => 'Monitoring';

  @override
  String get loginStatControl => 'Control';

  @override
  String get controlTitle => 'Joystick Control';

  @override
  String controlDirection(Object value) {
    return 'Direction: $value';
  }

  @override
  String controlConnection(Object value) {
    return 'Connection: $value';
  }

  @override
  String controlCommandSummary(Object linear, Object angular) {
    return 'linear: $linear | angular: $angular';
  }

  @override
  String get controlStop => 'STOP';

  @override
  String controlAck(Object linear, Object angular) {
    return 'Robot applied → linear: $linear | angular: $angular';
  }

  @override
  String get connectionDisconnected => 'Disconnected';

  @override
  String get connectionConnecting => 'Connecting';

  @override
  String get connectionConnected => 'Connected';

  @override
  String get connectionError => 'Connection Error';

  @override
  String get controlErrorSocketFailed =>
      'WebSocket connection could not be established.';

  @override
  String get controlErrorStopFailed => 'Stop command could not be sent.';

  @override
  String get controlErrorSendFailed => 'Command could not be sent.';

  @override
  String get directionCenter => 'Center';

  @override
  String get directionForward => 'Forward';

  @override
  String get directionBackward => 'Backward';

  @override
  String get directionRight => 'Right';

  @override
  String get directionLeft => 'Left';

  @override
  String get directionForwardRight => 'Forward-Right';

  @override
  String get directionForwardLeft => 'Forward-Left';

  @override
  String get directionBackwardRight => 'Backward-Right';

  @override
  String get directionBackwardLeft => 'Backward-Left';

  @override
  String get actionPhoto => 'Take Photo';

  @override
  String get actionVideo => 'Video Recording';

  @override
  String get actionIrToggle => 'Toggle IR';

  @override
  String get homeDataLoadError => 'Home screen data could not be loaded.';

  @override
  String get robotSelectorTitle => 'Robot Selection';

  @override
  String get robotSelectorSubtitle =>
      'Choose the robot you want to connect to before entering the control panel.';

  @override
  String get robotSelectorLoadError => 'Robot list could not be loaded.';

  @override
  String get robotListTitle => 'My Robots';

  @override
  String get robotListSubtitle =>
      'Select the robot you want to control. Once selected, the home screen opens with that robot\'s information.';

  @override
  String get robotStatusActive => 'Active';

  @override
  String get robotStatusReady => 'Ready';

  @override
  String get robotStatusMaintenance => 'Maintenance';

  @override
  String get robotStatusInactive => 'Inactive';

  @override
  String get robotConnectionStable => 'Stable';

  @override
  String get robotConnectionLocal => 'Local';

  @override
  String get robotConnectionLimited => 'Limited';

  @override
  String robotCharge(Object value) {
    return 'Charge %$value';
  }

  @override
  String get robotOpenSelected => 'Active Robot';

  @override
  String get robotOpenAction => 'Open This Robot';

  @override
  String robotLatency(Object value) {
    return 'Latency: $value ms';
  }

  @override
  String get mapRobotLabel => 'Robot';

  @override
  String get mapWaiting => 'Waiting for map data…';

  @override
  String get mapCameraPreview => 'Camera Preview';

  @override
  String get mapMarkerObstacle => 'Obstacle';

  @override
  String get mapMarkerTarget => 'Target';

  @override
  String get mapControlsTitle => 'Map Controls';

  @override
  String get mapClear => 'Clear';

  @override
  String get mapCenter => 'Center';

  @override
  String mapPosition(Object x, Object y) {
    return 'Position: X $x | Y $y';
  }

  @override
  String mapHeading(Object value) {
    return 'Heading: $value°';
  }

  @override
  String get mapObstacleDetection => 'Obstacle Detection';

  @override
  String get mapRouteTarget => 'Route Target';

  @override
  String get profileTitle => 'My Profile';

  @override
  String get profileSectionAppearance => 'Appearance and Language';

  @override
  String get profileDarkMode => 'Dark Mode';

  @override
  String get profileDarkModeOn => 'Dark theme is enabled';

  @override
  String get profileLightModeOn => 'Light theme is active';

  @override
  String get profileLanguageSelection => 'Language Selection';

  @override
  String get profileInterfaceLanguage => 'Interface language';

  @override
  String get profileSectionRobotManagement => 'Robot Management';

  @override
  String profileActiveRobot(Object name) {
    return 'Active: $name';
  }

  @override
  String profileSavedRobots(Object count) {
    return 'Saved: $count';
  }

  @override
  String get profileRobotToDelete => 'Robot to Delete';

  @override
  String get profileDeleteSelectedRobot => 'Delete Selected Robot';

  @override
  String get profileDeleteConfirmTitle => 'Delete robot?';

  @override
  String profileDeleteConfirmContent(Object name) {
    return '\"$name\" will be removed from the list.';
  }

  @override
  String get profileRobotToDeactivate => 'Robot to Deactivate';

  @override
  String get profileDeactivateSelectedRobot => 'Deactivate Selected Robot';

  @override
  String get profileDeactivateConfirmTitle => 'Deactivate robot?';

  @override
  String profileDeactivateConfirmContent(Object name) {
    return '\"$name\" will be deactivated. It stays in the list and can be selected again later.';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDeactivate => 'Deactivate';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSaving => 'Saving';

  @override
  String get commonResetDefault => 'Reset to Default';

  @override
  String get dashboardSectionStatusCards => 'Status Cards';

  @override
  String get dashboardSectionMapTopCards => 'Map Top Cards';

  @override
  String get dashboardSectionCameraButtons => 'Camera Buttons';

  @override
  String get dashboardSectionQuickActions => 'Quick Actions';

  @override
  String get dashboardSectionMainArea => 'Main Area';

  @override
  String get dashboardSectionSidePanel => 'Side Panel';

  @override
  String get dashboardSwapCameraJoystick =>
      'Swap camera and joystick positions';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardRobotStatusTitle => 'Robot Status';

  @override
  String get dashboardConnectionTitle => 'Connection & Performance';

  @override
  String get dashboardBatterySystemTitle => 'Battery & System';

  @override
  String get dashboardCameraTitle => 'Live Camera';

  @override
  String get dashboardMapTitle => 'LiDAR / Map';

  @override
  String get dashboardSensorsTitle => 'Sensor Status';

  @override
  String get dashboardMotionTitle => 'Motion Status';

  @override
  String get dashboardDetectionTitle => 'Detections';

  @override
  String get dashboardStatusOnline => 'Online';

  @override
  String get dashboardStatusOffline => 'Offline';

  @override
  String get dashboardConnectionActive => 'Active connection';

  @override
  String get dashboardConnectionInactive => 'No active connection';

  @override
  String get dashboardLastUpdate => 'Last update';

  @override
  String dashboardSecondsAgo(Object value) {
    return '${value}s ago';
  }

  @override
  String get dashboardActive => 'Active';

  @override
  String get dashboardInactive => 'Inactive';

  @override
  String get dashboardStreamLabel => 'Camera Stream';

  @override
  String get dashboardFpsLabel => 'FPS';

  @override
  String get dashboardPerformanceLabel => 'Performance';

  @override
  String get dashboardImuTitle => 'IMU (Inertial Unit)';

  @override
  String get dashboardImuAngularVelocity => 'Angular Velocity';

  @override
  String get dashboardImuAcceleration => 'Acceleration';

  @override
  String get dashboardImuOrientation => 'Orientation (R/P/Y)';

  @override
  String get dashboardImuUnavailable => 'No IMU data';

  @override
  String get dashboardTemperature => 'Temperature';

  @override
  String get dashboardPowerStatus => 'Power';

  @override
  String get dashboardPowerCharging => 'Charging';

  @override
  String get dashboardPowerDischarging => 'Discharging';

  @override
  String get dashboardHealthNormal => 'Normal';

  @override
  String get dashboardHealthWarning => 'Warning';

  @override
  String get dashboardHealthCritical => 'Critical';

  @override
  String get dashboardCameraRgb => 'RGB';

  @override
  String get dashboardCameraDepth => 'Depth';

  @override
  String get dashboardCameraNight => 'Night Vision';

  @override
  String get dashboardCameraThermal => 'Thermal';

  @override
  String get dashboardCameraPlaceholder => 'Live preview will appear here';

  @override
  String get dashboardStartRecording => 'Start Recording';

  @override
  String get dashboardStopRecording => 'Stop Recording';

  @override
  String get dashboardSensorLidar => 'LiDAR';

  @override
  String get dashboardSensorRgb => 'RGB Camera';

  @override
  String get dashboardSensorDepth => 'Depth Camera';

  @override
  String get dashboardSensorNight => 'Night Vision Camera';

  @override
  String get dashboardSensorThermal => 'Thermal Camera';

  @override
  String get dashboardSensorBattery => 'Battery';

  @override
  String get dashboardSensorTemperature => 'Temperature';

  @override
  String get dashboardSensorEncoder => 'Encoder';

  @override
  String get dashboardSensorSpeed => 'Robot Speed';

  @override
  String get dashboardSensorPosition => 'Position';

  @override
  String get dashboardSensorWheel => 'Wheel Rotation';

  @override
  String get dashboardSensorHeading => 'Heading';

  @override
  String get dashboardSensorStateOnline => 'Online';

  @override
  String get dashboardSensorStateOffline => 'Offline';

  @override
  String get dashboardSensorStateWarning => 'Warning';

  @override
  String get dashboardLinearSpeed => 'Linear Speed';

  @override
  String get dashboardAngularSpeed => 'Angular Speed';

  @override
  String get dashboardCurrentCommand => 'Current Command';

  @override
  String get dashboardLastCommand => 'Last Command';

  @override
  String get dashboardFacing => 'Facing';

  @override
  String get dashboardDetectionDoor => 'Door';

  @override
  String get dashboardDetectionObstacle => 'Obstacle';

  @override
  String get dashboardDetectionChair => 'Chair';

  @override
  String get dashboardDetectionPerson => 'Person';

  @override
  String get dashboardDetectionStairs => 'Stairs';

  @override
  String dashboardDetectionDetected(Object label) {
    return '$label detected';
  }

  @override
  String get dashboardConfidenceLabel => 'confidence';

  @override
  String get profileOperatorUser => 'Operator User';

  @override
  String profileActiveRobotLabel(Object name) {
    return 'Active robot: $name';
  }

  @override
  String get mediaArchiveTitle => 'Media Archive';

  @override
  String get mediaArchiveSubtitle => 'Photos and videos recorded on the robot.';

  @override
  String get mediaRefresh => 'Refresh';

  @override
  String get mediaFilterAll => 'All Archive';

  @override
  String get mediaFilterPhotos => 'Photos';

  @override
  String get mediaFilterVideos => 'Videos';

  @override
  String get mediaTypePhoto => 'Photo';

  @override
  String get mediaTypeVideo => 'Video';

  @override
  String get mediaEmptyTitle => 'No media saved yet';

  @override
  String get mediaEmptySubtitle =>
      'Photos and videos you capture will be listed here.';

  @override
  String get mediaLoadErrorTitle => 'Media could not be loaded';

  @override
  String get mediaPreviewBarrierLabel => 'Media Preview';

  @override
  String get mediaVideoError => 'Video could not be played.';

  @override
  String get captureSavedTitle => 'Photo saved';

  @override
  String get captureFailedTitle => 'Capture could not be completed';

  @override
  String get captureSavedMessage => 'Added to the archive.';

  @override
  String get captureInProgress => 'Capturing photo…';

  @override
  String get captureErrorTimeout => 'Timed out while reaching the robot.';

  @override
  String get captureErrorServer => 'The robot could not take the photo.';

  @override
  String get captureErrorNetwork =>
      'Could not reach the robot. Check the connection.';

  @override
  String get recordStartedTitle => 'Recording started';

  @override
  String get recordStartedMessage => 'Tap Video again to stop.';

  @override
  String get recordSavedTitle => 'Video saved';

  @override
  String get recordError => 'Recording failed';

  @override
  String get recordStarting => 'Starting recording…';

  @override
  String get recordStopping => 'Saving video…';

  @override
  String get recordingHint => 'Tap Video to stop';

  @override
  String get dashboardLayoutLoadError =>
      'Dashboard settings could not be loaded. Using the default layout.';

  @override
  String get mapSwapCameraControl => 'Swap camera and control column';

  @override
  String get mapSwapTopBottom => 'Swap top and bottom sections';

  @override
  String get mapSwapLidarCamera => 'Swap LiDAR and camera view';

  @override
  String get adminPanelTitle => 'Admin Panel';

  @override
  String get adminSidebarAdmin => 'Administrator';

  @override
  String get adminNavOverview => 'Overview';

  @override
  String get adminNavRobots => 'Robots';

  @override
  String get adminNavUsers => 'Users';

  @override
  String get adminNavAssignments => 'Assignments';

  @override
  String get adminOverviewTitle => 'Overview';

  @override
  String get adminOverviewSubtitle => 'Fleet and user summary';

  @override
  String get adminStatUsers => 'Users';

  @override
  String get adminStatRobots => 'Robots';

  @override
  String get adminStatAssignments => 'Assignments';

  @override
  String get adminStatOnline => 'Online Robots';

  @override
  String get adminUsersTitle => 'User Management';

  @override
  String get adminUsersSubtitle =>
      'Add operators and administrators, manage access';

  @override
  String get adminUsersEmpty => 'No users yet.';

  @override
  String get adminAddUser => 'Add User';

  @override
  String get adminFieldUsername => 'Username';

  @override
  String get adminFieldPassword => 'Password';

  @override
  String get adminFieldRole => 'Role';

  @override
  String get adminRoleAdmin => 'Administrator';

  @override
  String get adminRoleOperator => 'Operator';

  @override
  String get adminUserActive => 'Active';

  @override
  String get adminUserInactive => 'Inactive';

  @override
  String get adminRobotsTitle => 'Robot Management';

  @override
  String get adminRobotsSubtitle => 'Add robots, edit addresses, disable';

  @override
  String get adminRobotsEmpty => 'No robots yet.';

  @override
  String get adminAddRobot => 'Add Robot';

  @override
  String get adminFieldRobotId => 'Robot ID (e.g. robot_1)';

  @override
  String get adminFieldName => 'Name';

  @override
  String get adminFieldHost => 'Address (IP)';

  @override
  String get adminFieldPort => 'Port';

  @override
  String get adminRobotOnline => 'Online';

  @override
  String get adminRobotOffline => 'Offline';

  @override
  String get adminRobotDisable => 'Disable';

  @override
  String get adminRobotEnable => 'Enable';

  @override
  String get adminAssignmentsTitle => 'Assignment Management';

  @override
  String get adminAssignmentsSubtitle => 'Assign robots to operators';

  @override
  String get adminAssignmentsEmpty => 'No assignments yet.';

  @override
  String get adminAddAssignment => 'Add Assignment';

  @override
  String get adminSelectUser => 'Select operator';

  @override
  String get adminSelectRobot => 'Select robot';

  @override
  String get adminActionDelete => 'Delete';

  @override
  String get adminActionEdit => 'Edit';

  @override
  String get adminActionCancel => 'Cancel';

  @override
  String get adminActionSave => 'Save';

  @override
  String get adminActionAdd => 'Add';

  @override
  String get adminLoadError => 'Could not load data. Check your connection.';

  @override
  String get adminSaveError => 'Operation failed.';

  @override
  String get adminSaveSuccess => 'Saved.';

  @override
  String get adminFeatureUnavailable =>
      'This feature is not available in the backend yet.';

  @override
  String get adminConfirmDeleteTitle => 'Confirm deletion';

  @override
  String get adminConfirmDeleteUser => 'Delete this user?';

  @override
  String get adminConfirmDeleteRobot => 'Delete this robot?';

  @override
  String get adminConfirmDeleteAssignment => 'Remove this assignment?';

  @override
  String get adminValidationRequired => 'This field is required';

  @override
  String get adminUnassigned => 'Unknown';
}
