import 'package:flutter/foundation.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/recording_status.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/repository/capture_repository.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/service/media_capture_service.dart';

/// Video kaydinin aç/kapa durumunu yonetir. Dosya backend'de tutulur; durdurma
/// basarili olunca galeri (liste) yenilenerek yeni video gorunur.
class RecordingViewModel extends ChangeNotifier {
  RecordingViewModel(this._captureRepository);

  final CaptureRepository _captureRepository;

  RecordingStatus _status = RecordingStatus.idle;
  String? _errorMessageKey;
  CameraType? _recordingType;
  DateTime? _startedAt;

  RecordingStatus get status => _status;
  bool get isRecording => _status == RecordingStatus.recording;
  bool get isBusy =>
      _status == RecordingStatus.starting || _status == RecordingStatus.stopping;
  String? get errorMessageKey => _errorMessageKey;

  /// Kayit aktifse baslangic zamani (gecen sure gostergesi icin), aksi halde null.
  DateTime? get startedAt => _startedAt;

  /// Video butonunun davranisi: kayit yoksa baslat, varsa durdur.
  Future<void> toggle(CameraType cameraType) async {
    if (isBusy) return;
    if (_status == RecordingStatus.recording) {
      await _stop();
    } else {
      await _start(cameraType);
    }
  }

  Future<void> _start(CameraType cameraType) async {
    _status = RecordingStatus.starting;
    _errorMessageKey = null;
    notifyListeners();

    try {
      await _captureRepository.startRecording(cameraType);
      _recordingType = cameraType;
      _startedAt = DateTime.now();
      _status = RecordingStatus.recording;
    } on CaptureException catch (error) {
      _errorMessageKey = error.messageKey;
      _status = RecordingStatus.idle;
      _startedAt = null;
      _recordingType = null;
    } catch (_) {
      _errorMessageKey = 'capture_network_error';
      _status = RecordingStatus.idle;
      _startedAt = null;
      _recordingType = null;
    }
    notifyListeners();
  }

  Future<void> _stop() async {
    final type = _recordingType ?? CameraType.rgb;
    _status = RecordingStatus.stopping;
    _errorMessageKey = null;
    notifyListeners();

    try {
      await _captureRepository.stopRecording(type);
      _status = RecordingStatus.idle;
      _startedAt = null;
      _recordingType = null;
    } on CaptureException catch (error) {
      // Durdurulamadi: uygulama acisindan hala kayitta sayilir (tekrar denenebilir).
      _errorMessageKey = error.messageKey;
      _status = RecordingStatus.recording;
    } catch (_) {
      _errorMessageKey = 'capture_network_error';
      _status = RecordingStatus.recording;
    }
    notifyListeners();
  }
}
