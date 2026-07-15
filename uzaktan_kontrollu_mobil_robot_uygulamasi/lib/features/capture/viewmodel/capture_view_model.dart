import 'package:flutter/foundation.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/capture_status.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/repository/capture_repository.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/service/media_capture_service.dart';

/// Fotograf (snapshot) cekme akisinin durumunu yonetir. Dosya backend'de tutulur;
/// bu VM yalnizca tetikleme + durum/hata. Basari sonrasi galeri (liste) yenilenir.
class CaptureViewModel extends ChangeNotifier {
  CaptureViewModel(this._captureRepository);

  final CaptureRepository _captureRepository;

  CaptureStatus _status = CaptureStatus.idle;
  String? _errorMessageKey;

  CaptureStatus get status => _status;
  bool get isCapturing => _status == CaptureStatus.requesting;
  String? get errorMessageKey => _errorMessageKey;

  /// Secili kamera turu icin snapshot ister. Basarida `true` doner; hata olursa
  /// `false` doner ve [errorMessageKey] doldurulur.
  Future<bool> requestCapture(CameraType cameraType) async {
    if (_status == CaptureStatus.requesting) return false;

    _status = CaptureStatus.requesting;
    _errorMessageKey = null;
    notifyListeners();

    try {
      await _captureRepository.captureSnapshot(cameraType);
      _status = CaptureStatus.success;
      notifyListeners();
      return true;
    } on CaptureException catch (error) {
      _errorMessageKey = error.messageKey;
      _status = CaptureStatus.error;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessageKey = 'capture_network_error';
      _status = CaptureStatus.error;
      notifyListeners();
      return false;
    }
  }
}
