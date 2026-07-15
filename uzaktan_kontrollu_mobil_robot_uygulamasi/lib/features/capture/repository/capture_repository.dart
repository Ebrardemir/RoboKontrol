import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/media_item.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/service/media_capture_service.dart';

/// Foto/video cekme ve listeleme akisini yonetir. Dosyalar **backend'de** tutulur;
/// uygulama yalnizca komut gonderir (POST) ve listeyi (`GET /media`) cekip URL ile gosterir.
class CaptureRepository {
  CaptureRepository(this._mediaCaptureService);

  final MediaCaptureService _mediaCaptureService;

  /// Secili kamera turu icin backend'de snapshot tetikler. Hata olursa [CaptureException].
  Future<void> captureSnapshot(CameraType cameraType) async {
    await _mediaCaptureService.snapshot(cameraType);
  }

  /// Video kaydini baslatir.
  Future<void> startRecording(CameraType cameraType) async {
    await _mediaCaptureService.startRecording(cameraType);
  }

  /// Video kaydini durdurur (backend `.mp4`'u sonlandirir).
  Future<void> stopRecording(CameraType cameraType) async {
    await _mediaCaptureService.stopRecording(cameraType);
  }

  /// Tum medyayi (foto + video) cekim zamanina gore yeniden eskiye sirali dondurur.
  Future<List<MediaItem>> getMediaItems() async {
    final items = await _mediaCaptureService.listMedia();
    items.sort((a, b) {
      final left = a.capturedAt;
      final right = b.capturedAt;
      if (left == null && right == null) return b.name.compareTo(a.name);
      if (left == null) return 1;
      if (right == null) return -1;
      return right.compareTo(left);
    });
    return items;
  }
}
