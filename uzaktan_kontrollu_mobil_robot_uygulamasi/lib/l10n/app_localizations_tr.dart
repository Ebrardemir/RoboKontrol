// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'RoboKontrol';

  @override
  String get languageTurkish => 'Turkce';

  @override
  String get languageEnglish => 'Ingilizce';

  @override
  String get sidebarDashboard => 'Dashboard';

  @override
  String get sidebarHome => 'Anasayfa';

  @override
  String get sidebarRobots => 'Robotlarim';

  @override
  String get sidebarMap => 'Lidar Haritasi';

  @override
  String get sidebarMedia => 'Medya Arsivi';

  @override
  String get sidebarProfile => 'Profilim';

  @override
  String get sidebarCollapse => 'Daralt';

  @override
  String get sidebarEditPanel => 'Paneli Duzenle';

  @override
  String get sidebarEditHeaderSubtitle => 'Dashboard ogelerini duzenle';

  @override
  String get sidebarHiddenWidgetsTitle => 'Gizlenen Widgetlar';

  @override
  String get sidebarHiddenWidgetsSubtitle =>
      'Gizledigin ogeler burada listelenir ve tekrar eklenebilir.';

  @override
  String get sidebarHiddenWidgetsEmpty => 'Henuz gizlenen bir widget yok.';

  @override
  String get sidebarRestoreWidget => 'Geri Ekle';

  @override
  String get sidebarLogout => 'Cikis Yap';

  @override
  String get sidebarOperatorPanel => 'Operator Paneli';

  @override
  String get headerActiveRobot => 'Aktif Robot';

  @override
  String get headerConnection => 'Baglanti';

  @override
  String get headerLatency => 'Gecikme';

  @override
  String get headerBattery => 'Batarya';

  @override
  String get headerRobotSpeed => 'Robot Hizi';

  @override
  String get headerLastAction => 'Son Islem';

  @override
  String get cameraRec => 'REC';

  @override
  String get cameraSignal => 'Sinyal 89%';

  @override
  String get cameraLoading => 'Kamera baglaniyor...';

  @override
  String get cameraOfflineTitle => 'Kamera su an kapali.';

  @override
  String get cameraOfflineSubtitle =>
      'Yayin acildiginda goruntu burada akacak.';

  @override
  String get cameraFullscreenBarrierLabel => 'Kamera Tam Ekran';

  @override
  String get cameraModeRgb => 'Canli Kamera (RGB)';

  @override
  String get cameraModeThermal => 'Termal Gorusu';

  @override
  String get cameraModeNight => 'Gece Gorusu';

  @override
  String get cameraModeDepth => 'Derinlik Gorusu';

  @override
  String get cameraStatusLive => 'Canli';

  @override
  String get cameraStatusConnecting => 'Baglaniyor';

  @override
  String get cameraStatusOffline => 'Cevrimdisi';

  @override
  String get cameraRetry => 'Yeniden Dene';

  @override
  String get loginOperatorConsole => 'Operator Konsolu';

  @override
  String get loginTitle => 'Kontrol Merkezine Giris';

  @override
  String get loginSubtitle =>
      'Robot baglantilarinizi yonetmek icin operator hesabinizla giris yapin.';

  @override
  String get loginUsernameLabel => 'Kullanici Adi';

  @override
  String get loginUsernameRequired => 'Kullanici adi zorunludur.';

  @override
  String get loginPasswordLabel => 'Sifre';

  @override
  String get loginPasswordRequired => 'Sifre zorunludur.';

  @override
  String get loginPasswordMinLength => 'Sifre en az 4 karakter olmalidir.';

  @override
  String get loginSubmitting => 'Giris Yapiliyor';

  @override
  String get loginSubmit => 'Panele Giris';

  @override
  String get loginErrorInvalidCredentials =>
      'Giris basarisiz. Bilgileri kontrol edip tekrar deneyin.';

  @override
  String get loginInfoTitle =>
      'Mobil robot operasyonlarinizi tek ekrandan yonetin.';

  @override
  String get loginInfoSubtitle =>
      'Gercek zamanli kamera, telemetri ve hareket kontrolu icin optimize edilmis tablet arayuzu.';

  @override
  String get loginFeatureMultiCamera => 'Coklu kamera akis destegi';

  @override
  String get loginFeatureLowLatencyControl =>
      'Dusuk gecikmeli joystick komutlari';

  @override
  String get loginStatCamera => 'Kamera';

  @override
  String get loginStatMonitoring => 'Izleme';

  @override
  String get loginStatControl => 'Kontrol';

  @override
  String get controlTitle => 'Joystick Kontrol';

  @override
  String controlDirection(Object value) {
    return 'Yon: $value';
  }

  @override
  String controlConnection(Object value) {
    return 'Baglanti: $value';
  }

  @override
  String controlCommandSummary(Object linear, Object angular) {
    return 'linear: $linear | angular: $angular';
  }

  @override
  String get controlStop => 'STOP';

  @override
  String controlAck(Object linear, Object angular) {
    return 'Robot uyguladı → linear: $linear | angular: $angular';
  }

  @override
  String get connectionDisconnected => 'Bagli Degil';

  @override
  String get connectionConnecting => 'Baglaniyor';

  @override
  String get connectionConnected => 'Bagli';

  @override
  String get connectionError => 'Baglanti Hatasi';

  @override
  String get controlErrorSocketFailed => 'WebSocket baglantisi kurulamadi.';

  @override
  String get controlErrorStopFailed => 'Stop komutu gonderilemedi.';

  @override
  String get controlErrorSendFailed => 'Komut gonderilemedi.';

  @override
  String get directionCenter => 'Merkez';

  @override
  String get directionForward => 'Ileri';

  @override
  String get directionBackward => 'Geri';

  @override
  String get directionRight => 'Saga';

  @override
  String get directionLeft => 'Sola';

  @override
  String get directionForwardRight => 'Sag-Ileri';

  @override
  String get directionForwardLeft => 'Sol-Ileri';

  @override
  String get directionBackwardRight => 'Sag-Geri';

  @override
  String get directionBackwardLeft => 'Sol-Geri';

  @override
  String get actionPhoto => 'Foto Cek';

  @override
  String get actionVideo => 'Video Kaydi';

  @override
  String get actionIrToggle => 'IR Ac/Kapat';

  @override
  String get homeDataLoadError => 'Ana ekran verileri yuklenemedi.';

  @override
  String get robotSelectorTitle => 'Robot Secimi';

  @override
  String get robotSelectorSubtitle =>
      'Kontrol paneline gecmeden once baglanacaginiz robotu secin.';

  @override
  String get robotSelectorLoadError => 'Robot listesi yuklenemedi.';

  @override
  String get robotListTitle => 'Robotlarim';

  @override
  String get robotListSubtitle =>
      'Kontrol etmek istedigin robotu sec. Secim yaptiginda anasayfa, ilgili robot bilgileriyle acilir.';

  @override
  String get robotStatusActive => 'Aktif';

  @override
  String get robotStatusReady => 'Hazir';

  @override
  String get robotStatusMaintenance => 'Bakim';

  @override
  String get robotStatusInactive => 'Pasif';

  @override
  String get robotConnectionStable => 'Stabil';

  @override
  String get robotConnectionLocal => 'Lokal';

  @override
  String get robotConnectionLimited => 'Kisitli';

  @override
  String robotCharge(Object value) {
    return 'Sarj %$value';
  }

  @override
  String get robotOpenSelected => 'Aktif Robot';

  @override
  String get robotOpenAction => 'Bu Robotu Ac';

  @override
  String robotLatency(Object value) {
    return 'Gecikme: $value ms';
  }

  @override
  String get mapRobotLabel => 'Robot';

  @override
  String get mapWaiting => 'Harita verisi bekleniyor…';

  @override
  String get mapCameraPreview => 'Kamera Preview';

  @override
  String get mapMarkerObstacle => 'Engel';

  @override
  String get mapMarkerTarget => 'Hedef';

  @override
  String get mapControlsTitle => 'Harita Kontrolleri';

  @override
  String get mapClear => 'Temizle';

  @override
  String get mapCenter => 'Merkezle';

  @override
  String mapPosition(Object x, Object y) {
    return 'Konum: X $x | Y $y';
  }

  @override
  String mapHeading(Object value) {
    return 'Yon: $value°';
  }

  @override
  String get mapObstacleDetection => 'Engel Tespiti';

  @override
  String get mapRouteTarget => 'Rota Hedefi';

  @override
  String get profileTitle => 'Profilim';

  @override
  String get profileSectionAppearance => 'Gorunum ve Dil';

  @override
  String get profileDarkMode => 'Dark Mode';

  @override
  String get profileDarkModeOn => 'Koyu tema acik';

  @override
  String get profileLightModeOn => 'Acik tema aktif';

  @override
  String get profileLanguageSelection => 'Dil Secimi';

  @override
  String get profileInterfaceLanguage => 'Arayuz dili';

  @override
  String get profileSectionRobotManagement => 'Robot Yonetimi';

  @override
  String profileActiveRobot(Object name) {
    return 'Aktif: $name';
  }

  @override
  String profileSavedRobots(Object count) {
    return 'Kayitli: $count';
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
  String get profileRobotToDeactivate => 'Pasife Alinacak Robot';

  @override
  String get profileDeactivateSelectedRobot => 'Secilen Robotu Pasife Al';

  @override
  String get profileDeactivateConfirmTitle => 'Robot pasife alinsin mi?';

  @override
  String profileDeactivateConfirmContent(Object name) {
    return '\"$name\" pasife alinacak. Listede kalir, istediginde tekrar secebilirsin.';
  }

  @override
  String get commonCancel => 'Iptal';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonDeactivate => 'Pasife Al';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonSaving => 'Kaydediliyor';

  @override
  String get commonResetDefault => 'Varsayilana Don';

  @override
  String get dashboardSectionStatusCards => 'Durum Kartlari';

  @override
  String get dashboardSectionMapTopCards => 'Harita Ust Kartlari';

  @override
  String get dashboardSectionCameraButtons => 'Kamera Butonlari';

  @override
  String get dashboardSectionQuickActions => 'Hizli Islemler';

  @override
  String get dashboardSectionMainArea => 'Ana Alan';

  @override
  String get dashboardSectionSidePanel => 'Yan Panel';

  @override
  String get dashboardSwapCameraJoystick =>
      'Kamera ve joystick yerini degistir';

  @override
  String get dashboardTitle => 'Kontrol Paneli';

  @override
  String get dashboardRobotStatusTitle => 'Robot Durumu';

  @override
  String get dashboardConnectionTitle => 'Baglanti ve Performans';

  @override
  String get dashboardBatterySystemTitle => 'Batarya ve Sistem';

  @override
  String get dashboardCameraTitle => 'Canli Kamera';

  @override
  String get dashboardMapTitle => 'LiDAR / Harita';

  @override
  String get dashboardSensorsTitle => 'Sensor Durumu';

  @override
  String get dashboardMotionTitle => 'Hareket Durumu';

  @override
  String get dashboardDetectionTitle => 'Algilamalar';

  @override
  String get dashboardStatusOnline => 'Cevrimici';

  @override
  String get dashboardStatusOffline => 'Cevrimdisi';

  @override
  String get dashboardConnectionActive => 'Aktif baglanti';

  @override
  String get dashboardConnectionInactive => 'Aktif baglanti yok';

  @override
  String get dashboardLastUpdate => 'Son guncelleme';

  @override
  String dashboardSecondsAgo(Object value) {
    return '$value sn once';
  }

  @override
  String get dashboardActive => 'Aktif';

  @override
  String get dashboardInactive => 'Pasif';

  @override
  String get dashboardStreamLabel => 'Kamera Akisi';

  @override
  String get dashboardFpsLabel => 'FPS';

  @override
  String get dashboardPerformanceLabel => 'Performans';

  @override
  String get dashboardImuTitle => 'IMU (Atalet Olcumu)';

  @override
  String get dashboardImuAngularVelocity => 'Acisal Hiz';

  @override
  String get dashboardImuAcceleration => 'Ivme';

  @override
  String get dashboardImuOrientation => 'Yonelim (R/P/Y)';

  @override
  String get dashboardImuUnavailable => 'IMU verisi yok';

  @override
  String get dashboardTemperature => 'Sicaklik';

  @override
  String get dashboardPowerStatus => 'Guc';

  @override
  String get dashboardPowerCharging => 'Sarj Oluyor';

  @override
  String get dashboardPowerDischarging => 'Azaliyor';

  @override
  String get dashboardHealthNormal => 'Normal';

  @override
  String get dashboardHealthWarning => 'Uyari';

  @override
  String get dashboardHealthCritical => 'Kritik';

  @override
  String get dashboardCameraRgb => 'RGB';

  @override
  String get dashboardCameraDepth => 'Derinlik';

  @override
  String get dashboardCameraNight => 'Gece Gorusu';

  @override
  String get dashboardCameraThermal => 'Termal';

  @override
  String get dashboardCameraPlaceholder => 'Canli onizleme burada gorunecek';

  @override
  String get dashboardStartRecording => 'Kaydi Baslat';

  @override
  String get dashboardStopRecording => 'Kaydi Durdur';

  @override
  String get dashboardSensorLidar => 'LiDAR';

  @override
  String get dashboardSensorRgb => 'RGB Kamera';

  @override
  String get dashboardSensorDepth => 'Derinlik Kamerasi';

  @override
  String get dashboardSensorNight => 'Gece Gorus Kamerasi';

  @override
  String get dashboardSensorThermal => 'Termal Kamera';

  @override
  String get dashboardSensorBattery => 'Batarya';

  @override
  String get dashboardSensorTemperature => 'Sicaklik';

  @override
  String get dashboardSensorEncoder => 'Enkoder';

  @override
  String get dashboardSensorSpeed => 'Robot Hizi';

  @override
  String get dashboardSensorPosition => 'Konum';

  @override
  String get dashboardSensorWheel => 'Teker Donusu';

  @override
  String get dashboardSensorHeading => 'Yon';

  @override
  String get dashboardSensorStateOnline => 'Aktif';

  @override
  String get dashboardSensorStateOffline => 'Kapali';

  @override
  String get dashboardSensorStateWarning => 'Uyari';

  @override
  String get dashboardLinearSpeed => 'Dogrusal Hiz';

  @override
  String get dashboardAngularSpeed => 'Acisal Hiz';

  @override
  String get dashboardCurrentCommand => 'Mevcut Komut';

  @override
  String get dashboardLastCommand => 'Son Komut';

  @override
  String get dashboardFacing => 'Bakis Yonu';

  @override
  String get dashboardDetectionDoor => 'Kapi';

  @override
  String get dashboardDetectionObstacle => 'Engel';

  @override
  String get dashboardDetectionChair => 'Sandalye';

  @override
  String get dashboardDetectionPerson => 'Insan';

  @override
  String get dashboardDetectionStairs => 'Merdiven';

  @override
  String dashboardDetectionDetected(Object label) {
    return '$label algilandi';
  }

  @override
  String get dashboardConfidenceLabel => 'guven';

  @override
  String get profileOperatorUser => 'Operator Kullanici';

  @override
  String profileActiveRobotLabel(Object name) {
    return 'Aktif robot: $name';
  }

  @override
  String get mediaArchiveTitle => 'Medya Arsivi';

  @override
  String get mediaArchiveSubtitle => 'Robotta kaydedilen foto ve videolar.';

  @override
  String get mediaRefresh => 'Yenile';

  @override
  String get mediaFilterAll => 'Tum Arsiv';

  @override
  String get mediaFilterPhotos => 'Fotograflar';

  @override
  String get mediaFilterVideos => 'Videolar';

  @override
  String get mediaTypePhoto => 'Foto';

  @override
  String get mediaTypeVideo => 'Video';

  @override
  String get mediaEmptyTitle => 'Henuz kaydedilmis medya yok';

  @override
  String get mediaEmptySubtitle =>
      'Cektigin foto ve videolar burada listelenecek.';

  @override
  String get mediaLoadErrorTitle => 'Medya yuklenemedi';

  @override
  String get mediaPreviewBarrierLabel => 'Medya Onizleme';

  @override
  String get mediaVideoError => 'Video oynatilamadi.';

  @override
  String get captureSavedTitle => 'Fotograf kaydedildi';

  @override
  String get captureFailedTitle => 'Cekim tamamlanamadi';

  @override
  String get captureSavedMessage => 'Arsive eklendi.';

  @override
  String get captureInProgress => 'Fotograf cekiliyor…';

  @override
  String get captureErrorTimeout => 'Robota ulasilirken zaman asimi olustu.';

  @override
  String get captureErrorServer => 'Robot fotografi cekemedi.';

  @override
  String get captureErrorNetwork =>
      'Robota ulasilamadi. Baglantiyi kontrol edin.';

  @override
  String get recordStartedTitle => 'Kayit basladi';

  @override
  String get recordStartedMessage => 'Durdurmak icin tekrar Video\'ya bas.';

  @override
  String get recordSavedTitle => 'Video kaydedildi';

  @override
  String get recordError => 'Kayit basarisiz';

  @override
  String get recordStarting => 'Kayit baslatiliyor…';

  @override
  String get recordStopping => 'Video kaydediliyor…';

  @override
  String get recordingHint => 'Durdurmak icin Video\'ya bas';

  @override
  String get dashboardLayoutLoadError =>
      'Dashboard ayarlari yuklenemedi. Varsayilan duzen kullaniliyor.';

  @override
  String get mapSwapCameraControl => 'Kamera ve kontrol kolonunu yer degistir';

  @override
  String get mapSwapTopBottom => 'Ust ve alt bolumu yer degistir';

  @override
  String get mapSwapLidarCamera => 'Lidar ve kamera gorunumunu degistir';

  @override
  String get adminPanelTitle => 'Yonetim Paneli';

  @override
  String get adminSidebarAdmin => 'Yonetici';

  @override
  String get adminNavOverview => 'Genel Bakis';

  @override
  String get adminNavRobots => 'Robotlar';

  @override
  String get adminNavUsers => 'Kullanicilar';

  @override
  String get adminNavAssignments => 'Atamalar';

  @override
  String get adminOverviewTitle => 'Genel Bakis';

  @override
  String get adminOverviewSubtitle => 'Filo ve kullanici ozeti';

  @override
  String get adminStatUsers => 'Kullanici';

  @override
  String get adminStatRobots => 'Robot';

  @override
  String get adminStatAssignments => 'Atama';

  @override
  String get adminStatOnline => 'Cevrimici Robot';

  @override
  String get adminUsersTitle => 'Kullanici Yonetimi';

  @override
  String get adminUsersSubtitle => 'Operator ve yonetici ekle, erisimi yonet';

  @override
  String get adminUsersEmpty => 'Henuz kullanici yok.';

  @override
  String get adminAddUser => 'Kullanici Ekle';

  @override
  String get adminFieldUsername => 'Kullanici adi';

  @override
  String get adminFieldPassword => 'Parola';

  @override
  String get adminFieldRole => 'Rol';

  @override
  String get adminRoleAdmin => 'Yonetici';

  @override
  String get adminRoleOperator => 'Operator';

  @override
  String get adminUserActive => 'Aktif';

  @override
  String get adminUserInactive => 'Pasif';

  @override
  String get adminRobotsTitle => 'Robot Yonetimi';

  @override
  String get adminRobotsSubtitle =>
      'Robot ekle, adres duzenle, devre disi birak';

  @override
  String get adminRobotsEmpty => 'Henuz robot yok.';

  @override
  String get adminAddRobot => 'Robot Ekle';

  @override
  String get adminFieldRobotId => 'Robot ID (orn. robot_1)';

  @override
  String get adminFieldName => 'Ad';

  @override
  String get adminFieldHost => 'Adres (IP)';

  @override
  String get adminFieldPort => 'Port';

  @override
  String get adminRobotOnline => 'Cevrimici';

  @override
  String get adminRobotOffline => 'Cevrimdisi';

  @override
  String get adminRobotDisable => 'Devre Disi Birak';

  @override
  String get adminRobotEnable => 'Aktiflestir';

  @override
  String get adminAssignmentsTitle => 'Atama Yonetimi';

  @override
  String get adminAssignmentsSubtitle => 'Operatorlere robot ata';

  @override
  String get adminAssignmentsEmpty => 'Henuz atama yok.';

  @override
  String get adminAddAssignment => 'Atama Ekle';

  @override
  String get adminSelectUser => 'Operator sec';

  @override
  String get adminSelectRobot => 'Robot sec';

  @override
  String get adminActionDelete => 'Sil';

  @override
  String get adminActionEdit => 'Duzenle';

  @override
  String get adminActionCancel => 'Iptal';

  @override
  String get adminActionSave => 'Kaydet';

  @override
  String get adminActionAdd => 'Ekle';

  @override
  String get adminLoadError => 'Veriler yuklenemedi. Baglantiyi kontrol et.';

  @override
  String get adminSaveError => 'Islem basarisiz oldu.';

  @override
  String get adminSaveSuccess => 'Kaydedildi.';

  @override
  String get adminFeatureUnavailable =>
      'Bu ozellik backend\'de henuz hazir degil.';

  @override
  String get adminConfirmDeleteTitle => 'Silmeyi onayla';

  @override
  String get adminConfirmDeleteUser => 'Bu kullanici silinsin mi?';

  @override
  String get adminConfirmDeleteRobot => 'Bu robot silinsin mi?';

  @override
  String get adminConfirmDeleteAssignment => 'Bu atama kaldirilsin mi?';

  @override
  String get adminValidationRequired => 'Bu alan zorunlu';

  @override
  String get adminUnassigned => 'Bilinmiyor';
}
