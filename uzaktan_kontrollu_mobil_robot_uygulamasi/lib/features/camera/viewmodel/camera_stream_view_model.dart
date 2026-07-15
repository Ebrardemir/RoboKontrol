import 'package:flutter/foundation.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/service/camera_stream_service.dart';

/// Aktif kamera turunu, akis adresini ve canli baglanti durumunu yonetir.
///
/// Akisin asil ag islerini [CameraStreamService] + [MjpegStreamView] yapar; bu
/// VM gozlemlenebilir durumu (secili tur, baglanti durumu, hata, yeniden baglanma
/// jetonu) tutar. Mod chip secimi [HomeViewModel] ile senkronlanir (bkz. HomeView).
class CameraStreamViewModel extends ChangeNotifier {
  CameraStreamViewModel(
    this._service, {
    CameraType initialType = CameraType.rgb,
  }) : _selectedType = initialType;

  final CameraStreamService _service;

  CameraType _selectedType;
  CameraConnectionState _connectionState = CameraConnectionState.connecting;
  String? _errorMessageKey;
  int _reconnectToken = 0;

  CameraType get selectedType => _selectedType;

  /// Secili kamera turu icin guncel MJPEG akis adresi.
  String get currentStreamUrl => _service.streamUrlFor(_selectedType);

  /// Canli akisin anlik durumu (connecting / live / error).
  CameraConnectionState get connectionState => _connectionState;

  /// Hata durumunda gosterilecek l10n anahtari (yoksa null).
  String? get errorMessageKey => _errorMessageKey;

  /// View'in yeniden baglanmasini tetikleyen jeton; her [retry] cagrisinda artar.
  int get reconnectToken => _reconnectToken;

  bool get isLive => _connectionState == CameraConnectionState.live;
  bool get hasError => _connectionState == CameraConnectionState.error;

  /// Kamera turunu degistirir; akis adresi degisecegi icin durumu "connecting"e
  /// ceker (View yeni adrese baglanip gercek durumu bildirecek).
  void selectType(CameraType type) {
    if (_selectedType == type) return;
    _selectedType = type;
    _connectionState = CameraConnectionState.connecting;
    _errorMessageKey = null;
    notifyListeners();
  }

  /// UI'daki string mod kimligi ('rgb', 'thermal'...) ile secim yapar.
  void selectById(String modeId) => selectType(CameraTypeX.fromId(modeId));

  /// View ([MjpegStreamView]) tarafindan cagirilir: gercek baglanti durumunu bildirir.
  void reportState(CameraConnectionState state, [String? errorKey]) {
    final nextError = state == CameraConnectionState.error
        ? (errorKey ?? 'camera_stream_failed')
        : null;
    if (_connectionState == state && _errorMessageKey == nextError) return;
    _connectionState = state;
    _errorMessageKey = nextError;
    notifyListeners();
  }

  /// Kullanici "yeniden dene" dediginde: jetonu artirir, durumu connecting yapar.
  void retry() {
    _reconnectToken++;
    _connectionState = CameraConnectionState.connecting;
    _errorMessageKey = null;
    notifyListeners();
  }
}
