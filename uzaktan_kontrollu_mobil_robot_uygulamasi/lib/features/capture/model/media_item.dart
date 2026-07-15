import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/config/app_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/media_type.dart';

/// Backend'in `GET /media` listesindeki tek bir medya ogesi (foto/video).
///
/// Dosyalar backend'de tutulur; uygulama bunlari URL ile gosterir/oynatir
/// (`Image.network` / `VideoPlayerController.networkUrl`).
class MediaItem {
  const MediaItem({
    required this.name,
    required this.url,
    required this.type,
    this.capturedAt,
  });

  /// Benzersiz dosya adi (ayni zamanda kimlik).
  final String name;

  /// Tam erisim adresi (orn. `http://<host>:8080/media/snapshots/...jpg`).
  final String url;

  final MediaType type;

  /// Dosya adindan ayristirilan cekim zamani (yoksa null).
  final DateTime? capturedAt;

  String get id => name;

  /// Robot backend dosya indirmede de JWT bekler. Bu getter, dosya adresine
  /// robot-token'i `?token=...` query param olarak ekler (Image.network /
  /// VideoPlayer header tasiyamadigi icin). Token yoksa url aynen doner.
  String get authedUrl {
    final token = AppConfig.robotToken;
    if (token == null || token.isEmpty) return url;
    final sep = url.contains('?') ? '&' : '?';
    return '$url${sep}token=${Uri.encodeQueryComponent(token)}';
  }

  /// Backend ogesinden olusturur; dosya adindan `_YYYYMMDD_HHMMSS` desenini
  /// ayristirarak [capturedAt] uretir.
  factory MediaItem.fromBackend({
    required String name,
    required String url,
    required MediaType type,
  }) {
    return MediaItem(
      name: name,
      url: url,
      type: type,
      capturedAt: _parseTimestamp(name),
    );
  }

  static DateTime? _parseTimestamp(String name) {
    final match = RegExp(r'(\d{8})_(\d{6})').firstMatch(name);
    if (match == null) return null;
    final d = match.group(1)!;
    final t = match.group(2)!;
    return DateTime.tryParse(
      '${d.substring(0, 4)}-${d.substring(4, 6)}-${d.substring(6, 8)} '
      '${t.substring(0, 2)}:${t.substring(2, 4)}:${t.substring(4, 6)}',
    );
  }
}
