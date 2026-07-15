import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/config/app_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';

/// Kamera akisinda olusan tiplenmis hata. [messageKey] sunum katmaninda
/// (l10n) cevrilecek anahtardir.
class CameraStreamException implements Exception {
  const CameraStreamException(this.messageKey, {this.statusCode});

  final String messageKey;
  final int? statusCode;

  @override
  String toString() =>
      'CameraStreamException($messageKey, status: $statusCode)';
}

/// Kamera turune gore MJPEG akis adresini ureten ve akisi acan servis.
abstract class CameraStreamService {
  /// Verilen tur icin `GET /stream/{type}` adresini dondurur.
  String streamUrlFor(CameraType type);

  /// MJPEG akisini acar ve cozulen JPEG karelerini ([Uint8List]) yayinlar.
  ///
  /// Baglanti hatasi / kopma durumunda stream **hata** ile sonlanir
  /// ([CameraStreamException]); yeniden baglanma kararini cagiran taraf verir.
  Stream<Uint8List> openStream(String url, {Duration timeout});
}

class MjpegCameraStreamService implements CameraStreamService {
  @override
  String streamUrlFor(CameraType type) {
    final base = AppConfig.cameraStreamUrl.trim();
    final normalized =
        base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final url = '$normalized/${type.wireName}';

    // Robot backend'i JWT bekler: token'i query param olarak ekle (MJPEG GET'te
    // header tasimak zor oldugu icin). Token yoksa adres aynen kalir.
    final token = AppConfig.robotToken;
    if (token == null || token.isEmpty) return url;
    final sep = url.contains('?') ? '&' : '?';
    return '$url${sep}token=${Uri.encodeQueryComponent(token)}';
  }

  @override
  Stream<Uint8List> openStream(
    String url, {
    Duration timeout = const Duration(seconds: 10),
  }) {
    final uri = Uri.tryParse(url);
    http.Client? client;
    StreamSubscription<List<int>>? sub;
    late StreamController<Uint8List> controller;

    Future<void> start() async {
      if (uri == null || !uri.hasScheme) {
        controller.addError(const CameraStreamException('camera_invalid_url'));
        return;
      }

      try {
        client = http.Client();
        final request = http.Request('GET', uri);
        final response = await client!.send(request).timeout(timeout);

        if (response.statusCode < 200 || response.statusCode >= 300) {
          controller.addError(
            CameraStreamException(
              'camera_http_error',
              statusCode: response.statusCode,
            ),
          );
          return;
        }

        var carry = <int>[];

        void emit(List<int> bytes) {
          // Gecerli JPEG: 0xFFD8 ile baslar, 0xFFD9 ile biter.
          if (bytes.length < 4) return;
          if (bytes.first == 0xFF &&
              bytes[1] == 0xD8 &&
              bytes[bytes.length - 2] == 0xFF &&
              bytes.last == 0xD9) {
            controller.add(Uint8List.fromList(bytes));
          }
        }

        sub = response.stream.listen(
          (chunk) {
            if (chunk.isEmpty) return;

            // Onceki chunk 0xFF ile bitip bu chunk 0xD9 ile basliyorsa kareyi kapat.
            if (carry.isNotEmpty && carry.last == 0xFF && chunk.first == 0xD9) {
              carry.add(chunk.first);
              emit(carry);
              carry = <int>[];
            }

            for (var i = 0; i < chunk.length - 1; i++) {
              final current = chunk[i];
              final next = chunk[i + 1];

              if (current == 0xFF && next == 0xD8) {
                carry = <int>[current];
              } else if (current == 0xFF && next == 0xD9 && carry.isNotEmpty) {
                carry.addAll(<int>[current, next]);
                emit(carry);
                carry = <int>[];
              } else if (carry.isNotEmpty) {
                carry.add(current);
                if (i == chunk.length - 2) {
                  carry.add(next);
                }
              }
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            controller.addError(const CameraStreamException('camera_stream_failed'));
          },
          onDone: () {
            // Sunucu akisi kapatti: cagiran taraf yeniden baglanmaya karar verir.
            if (!controller.isClosed) controller.close();
          },
          cancelOnError: true,
        );
      } on TimeoutException {
        controller.addError(const CameraStreamException('camera_timeout'));
      } catch (_) {
        controller.addError(const CameraStreamException('camera_connect_failed'));
      }
    }

    controller = StreamController<Uint8List>(
      onListen: start,
      onCancel: () async {
        await sub?.cancel();
        sub = null;
        client?.close();
        client = null;
      },
    );

    return controller.stream;
  }
}
