/// Backend'in foto/video uclarinin ortak cevap modeli.
///
/// Ornek (snapshot / record_start / record_stop hepsi ayni sekil):
/// ```json
/// { "status": "ok", "type": "snapshot", "camera": "rgb",
///   "file": "media/snapshots/rgb_...jpg" }
/// ```
class CaptureResponse {
  const CaptureResponse({
    required this.status,
    required this.camera,
    required this.file,
  });

  final String status;
  final String camera;

  /// Backend'e gore **goreli** dosya yolu; tam URL `AppConfig.baseUrl` ile elde edilir.
  final String file;

  bool get isOk => status.toLowerCase() == 'ok' && file.isNotEmpty;

  factory CaptureResponse.fromJson(Map<String, dynamic> json) {
    return CaptureResponse(
      status: json['status'] as String? ?? '',
      camera: json['camera'] as String? ?? '',
      file: json['file'] as String? ?? '',
    );
  }
}
