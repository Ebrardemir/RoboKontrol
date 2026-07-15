import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/config/app_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/capture_response.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/media_item.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/media_type.dart';

/// Foto/video cekiminde olusan tiplenmis hata. [messageKey] sunum katmaninda
/// (l10n, `localizeCaptureError`) cevrilecek anahtardir.
class CaptureException implements Exception {
  const CaptureException(this.messageKey, {this.statusCode});

  final String messageKey;
  final int? statusCode;

  @override
  String toString() => 'CaptureException($messageKey, status: $statusCode)';
}

/// Backend tarafinda foto (snapshot) ve video (record) cekme + indirme servisi.
/// Tum uclar ayni cevap sekline (`CaptureResponse`) sahiptir.
abstract class MediaCaptureService {
  /// `POST /snapshot/{type}`.
  Future<CaptureResponse> snapshot(CameraType type);

  /// `POST /record/start/{type}`.
  Future<CaptureResponse> startRecording(CameraType type);

  /// `POST /record/stop/{type}` (cevaptaki `file` nihai `.mp4`).
  Future<CaptureResponse> stopRecording(CameraType type);

  /// `GET /media` → kayitli tum foto ve videolarin listesi.
  Future<List<MediaItem>> listMedia();
}

class HttpMediaCaptureService implements MediaCaptureService {
  HttpMediaCaptureService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _commandTimeout = Duration(seconds: 15);

  /// Robot backend'i JWT bekler: token varsa Bearer header'i eklenir.
  Map<String, String> get _authHeaders {
    final token = AppConfig.robotToken;
    if (token == null || token.isEmpty) return const {};
    return {'Authorization': 'Bearer $token'};
  }

  @override
  Future<CaptureResponse> snapshot(CameraType type) =>
      _postForResponse('/snapshot/${type.wireName}');

  @override
  Future<CaptureResponse> startRecording(CameraType type) =>
      _postForResponse('/record/start/${type.wireName}');

  @override
  Future<CaptureResponse> stopRecording(CameraType type) =>
      _postForResponse('/record/stop/${type.wireName}');

  Future<CaptureResponse> _postForResponse(String path) async {
    final uri = Uri.tryParse('${AppConfig.baseUrl}$path');
    if (uri == null) {
      throw const CaptureException('capture_bad_url');
    }

    http.Response response;
    try {
      response = await _client.post(uri, headers: _authHeaders).timeout(_commandTimeout);
    } on TimeoutException {
      throw const CaptureException('capture_timeout');
    } catch (_) {
      throw const CaptureException('capture_network_error');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CaptureException('capture_server_error', statusCode: response.statusCode);
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const CaptureException('capture_bad_response');
      }
      final result = CaptureResponse.fromJson(decoded);
      if (!result.isOk) {
        throw const CaptureException('capture_bad_response');
      }
      return result;
    } on CaptureException {
      rethrow;
    } catch (_) {
      throw const CaptureException('capture_bad_response');
    }
  }

  @override
  Future<List<MediaItem>> listMedia() async {
    final uri = Uri.tryParse('${AppConfig.baseUrl}/media');
    if (uri == null) {
      throw const CaptureException('capture_bad_url');
    }

    http.Response response;
    try {
      response = await _client.get(uri, headers: _authHeaders).timeout(_commandTimeout);
    } on TimeoutException {
      throw const CaptureException('capture_timeout');
    } catch (_) {
      throw const CaptureException('capture_network_error');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CaptureException('capture_server_error', statusCode: response.statusCode);
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const CaptureException('capture_bad_response');
      }
      return [
        ..._parseList(decoded['snapshots'], MediaType.photo),
        ..._parseList(decoded['recordings'], MediaType.video),
      ];
    } on CaptureException {
      rethrow;
    } catch (_) {
      throw const CaptureException('capture_bad_response');
    }
  }

  Iterable<MediaItem> _parseList(Object? rawList, MediaType type) sync* {
    if (rawList is! List) return;
    for (final entry in rawList) {
      if (entry is! Map<String, dynamic>) continue;
      final name = entry['name'] as String?;
      final url = entry['url'] as String?;
      if (name == null || url == null || name.isEmpty || url.isEmpty) continue;
      yield MediaItem.fromBackend(name: name, url: url, type: type);
    }
  }
}
