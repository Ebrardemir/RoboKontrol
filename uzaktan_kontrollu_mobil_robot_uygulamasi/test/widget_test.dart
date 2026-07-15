// Projeye ait temel birim testleri.
//
// Not: Önceki surumde Flutter sablonundan kalan ve uygulamada olmayan bir
// "counter" widget'ini test eden ornek kod vardi; kaldirildi. Asagidaki testler
// gercek modelleri (MotionCommand, RobotSummary) doğrular.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/config/app_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/capture_response.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/media_item.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/media_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/model/recording_status.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/repository/capture_repository.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/service/media_capture_service.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/viewmodel/recording_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/service/camera_stream_service.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/viewmodel/camera_stream_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/control/models/motion_command.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/control/services/control_socket_service.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/control/viewmodel/control_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/models/robot_summary.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/occupancy_map.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/viewmodel/telemetry_view_model.dart';

/// Ag erisimi olmadan VM'i test etmek icin sahte servis.
class _FakeCameraStreamService implements CameraStreamService {
  @override
  String streamUrlFor(CameraType type) => '/stream/${type.wireName}';

  @override
  Stream<Uint8List> openStream(String url,
          {Duration timeout = const Duration(seconds: 10)}) =>
      const Stream<Uint8List>.empty();
}

/// Gercek WebSocket olmadan kontrol akisini test etmek icin sahte socket.
class _FakeControlSocketService implements ControlSocketService {
  final StreamController<Object?> _controller =
      StreamController<Object?>.broadcast();
  final List<MotionCommand> sent = [];
  bool _connected = false;

  @override
  bool get isConnected => _connected;

  @override
  Stream<Object?> get messages => _controller.stream;

  @override
  Future<void> connect(String url) async => _connected = true;

  @override
  void send(MotionCommand command) => sent.add(command);

  @override
  Future<void> disconnect() async => _connected = false;

  void emit(Object? message) => _controller.add(message);
}

/// Ag olmadan VM'leri test etmek icin sahte medya servisi.
class _FakeMediaCaptureService implements MediaCaptureService {
  @override
  Future<CaptureResponse> snapshot(CameraType type) async =>
      const CaptureResponse(status: 'ok', camera: 'rgb', file: 'x.jpg');
  @override
  Future<CaptureResponse> startRecording(CameraType type) async =>
      const CaptureResponse(status: 'ok', camera: 'rgb', file: 'x.mp4');
  @override
  Future<CaptureResponse> stopRecording(CameraType type) async =>
      const CaptureResponse(status: 'ok', camera: 'rgb', file: 'x.mp4');
  @override
  Future<List<MediaItem>> listMedia() async => const [];
}

void main() {
  group('MotionCommand', () {
    test('stop() sifir hiz uretir', () {
      final command = MotionCommand.stop();
      expect(command.linear, 0);
      expect(command.angular, 0);
    });

    test('toJson linear ve angular alanlarini icerir', () {
      const command = MotionCommand(linear: 0.25, angular: -1.5);
      expect(command.toJson(), {'linear': 0.25, 'angular': -1.5});
    });
  });

  group('RobotSummary', () {
    const robot = RobotSummary(
      name: 'Atlas-01',
      status: RobotStatus.active,
      connection: RobotConnection.stable,
      battery: 88,
      latencyMs: 12.1,
      speedText: '0.42 m/s',
    );

    test('batteryText ve latencyText dogru bicimlenir', () {
      expect(robot.batteryText, '%88');
      expect(robot.latencyText, '12.1 ms');
    });

    test('copyWith yalnizca verilen alani degistirir', () {
      final updated = robot.copyWith(battery: 50);
      expect(updated.battery, 50);
      expect(updated.name, 'Atlas-01');
    });
  });

  group('MjpegCameraStreamService.streamUrlFor', () {
    final service = MjpegCameraStreamService();

    tearDown(AppConfig.reset);

    test('yerel IP: /stream/{type} turetilir', () {
      AppConfig.setBaseUrl('http://10.0.0.5:8080');
      expect(service.streamUrlFor(CameraType.rgb),
          'http://10.0.0.5:8080/stream/rgb');
      expect(service.streamUrlFor(CameraType.thermal),
          'http://10.0.0.5:8080/stream/thermal');
    });

    test('wsUrl: ayri URL set edilince o kullanilir', () {
      AppConfig.setWsUrl('wss://abc123.ngrok-free.app/ws');
      expect(AppConfig.wsUrl, 'wss://abc123.ngrok-free.app/ws');
    });

    test('wsUrl: ayri URL temizlenince baseUrl https->wss turetilir', () {
      AppConfig.setBaseUrl('https://xxx.ngrok-free.dev');
      AppConfig.setWsUrl(null); // bos → baseUrl'den turetmeye gec
      expect(AppConfig.wsUrl, 'wss://xxx.ngrok-free.dev/ws');
    });

    test('sema olmadan girilirse http eklenir', () {
      AppConfig.setBaseUrl('192.168.1.50:8080');
      expect(AppConfig.baseUrl, 'http://192.168.1.50:8080');
    });
  });

  group('CameraStreamViewModel', () {
    test('baslangic durumu rgb + connecting', () {
      final vm = CameraStreamViewModel(_FakeCameraStreamService());
      expect(vm.selectedType, CameraType.rgb);
      expect(vm.connectionState, CameraConnectionState.connecting);
    });

    test('selectById turu degistirir ve durumu connecting yapar', () {
      final vm = CameraStreamViewModel(_FakeCameraStreamService());
      vm.reportState(CameraConnectionState.live);
      vm.selectById('thermal');
      expect(vm.selectedType, CameraType.thermal);
      expect(vm.currentStreamUrl, '/stream/thermal');
      expect(vm.connectionState, CameraConnectionState.connecting);
    });

    test('reportState hata anahtarini tasir, retry jetonu artirir', () {
      final vm = CameraStreamViewModel(_FakeCameraStreamService());
      vm.reportState(CameraConnectionState.error, 'camera_timeout');
      expect(vm.hasError, isTrue);
      expect(vm.errorMessageKey, 'camera_timeout');

      final tokenBefore = vm.reconnectToken;
      vm.retry();
      expect(vm.reconnectToken, tokenBefore + 1);
      expect(vm.connectionState, CameraConnectionState.connecting);
      expect(vm.errorMessageKey, isNull);
    });
  });

  group('ControlViewModel', () {
    test('emergencyStop bagli degilse baglanir ve (0,0) gonderir', () async {
      final svc = _FakeControlSocketService();
      final vm = ControlViewModel(svc);
      await vm.emergencyStop();
      expect(svc.isConnected, isTrue);
      expect(svc.sent.last.linear, 0);
      expect(svc.sent.last.angular, 0);
    });

    test('cmd_ack mesaji appliedCommand ve ackStatus gunceller', () async {
      final svc = _FakeControlSocketService();
      final vm = ControlViewModel(svc);
      svc.emit('{"type":"cmd_ack","status":"ok","linear":0.2,"angular":0.0}');
      await Future<void>.delayed(Duration.zero);
      expect(vm.ackStatus, 'ok');
      expect(vm.appliedCommand?.linear, 0.2);
      expect(vm.appliedCommand?.angular, 0.0);
    });
  });

  group('CaptureResponse', () {
    test('fromJson + isOk', () {
      final ok = CaptureResponse.fromJson(const {
        'status': 'ok',
        'camera': 'rgb',
        'file': 'media/snapshots/x.jpg',
      });
      expect(ok.isOk, isTrue);
      expect(ok.file, 'media/snapshots/x.jpg');

      final bad = CaptureResponse.fromJson(const {'status': 'error', 'file': ''});
      expect(bad.isOk, isFalse);
    });
  });

  group('HttpMediaCaptureService', () {
    tearDown(AppConfig.reset);

    test('snapshot dogru endpoint POST eder ve cevabi parse eder', () async {
      final service = HttpMediaCaptureService(
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, endsWith('/snapshot/thermal'));
          return http.Response(
            '{"status":"ok","type":"snapshot","camera":"thermal","file":"media/snapshots/t.jpg"}',
            200,
          );
        }),
      );
      final result = await service.snapshot(CameraType.thermal);
      expect(result.isOk, isTrue);
      expect(result.file, 'media/snapshots/t.jpg');
    });

    test('record start/stop dogru endpointlere POST eder', () async {
      final paths = <String>[];
      final service = HttpMediaCaptureService(
        client: MockClient((request) async {
          paths.add(request.url.path);
          return http.Response(
            '{"status":"ok","type":"record","camera":"rgb","file":"media/recordings/r.mp4"}',
            200,
          );
        }),
      );
      await service.startRecording(CameraType.rgb);
      await service.stopRecording(CameraType.rgb);
      expect(paths[0], endsWith('/record/start/rgb'));
      expect(paths[1], endsWith('/record/stop/rgb'));
    });

    test('500 -> capture_server_error', () {
      final service = HttpMediaCaptureService(
        client: MockClient((_) async => http.Response('err', 500)),
      );
      expect(
        () => service.snapshot(CameraType.rgb),
        throwsA(isA<CaptureException>()
            .having((e) => e.messageKey, 'messageKey', 'capture_server_error')),
      );
    });

    test('bozuk JSON -> capture_bad_response', () {
      final service = HttpMediaCaptureService(
        client: MockClient((_) async => http.Response('<<not json>>', 200)),
      );
      expect(
        () => service.snapshot(CameraType.rgb),
        throwsA(isA<CaptureException>()
            .having((e) => e.messageKey, 'messageKey', 'capture_bad_response')),
      );
    });

    test('listMedia snapshots + recordings ayristirir', () async {
      final service = HttpMediaCaptureService(
        client: MockClient((request) async {
          expect(request.url.path, endsWith('/media'));
          return http.Response(
            '{"status":"ok",'
            '"snapshots":[{"name":"rgb_snapshot_20260601_181200.jpg","url":"http://h/media/snapshots/a.jpg"}],'
            '"recordings":[{"name":"rgb_record_20260601_181300.mp4","url":"http://h/media/recordings/b.mp4"}]}',
            200,
          );
        }),
      );
      final items = await service.listMedia();
      expect(items.length, 2);
      expect(items.where((e) => e.type == MediaType.photo).length, 1);
      expect(items.where((e) => e.type == MediaType.video).length, 1);
      expect(items.first.capturedAt, isNotNull);
    });
  });

  group('RecordingViewModel', () {
    test('toggle once baslatir, sonra durdurur', () async {
      final vm = RecordingViewModel(CaptureRepository(_FakeMediaCaptureService()));
      expect(vm.isRecording, isFalse);

      await vm.toggle(CameraType.rgb);
      expect(vm.isRecording, isTrue);
      expect(vm.status, RecordingStatus.recording);

      await vm.toggle(CameraType.rgb);
      expect(vm.isRecording, isFalse);
      expect(vm.status, RecordingStatus.idle);
    });
  });

  group('OccupancyMap', () {
    test('fromJson + cellAt (satir-oncelikli)', () {
      final map = OccupancyMap.fromJson(const {
        'width': 2,
        'height': 2,
        'resolution': 0.05,
        'origin': {'x': -1.0, 'y': -2.0},
        'data': [0, 100, -1, 0],
      });
      expect(map.isValid, isTrue);
      expect(map.originX, -1.0);
      expect(map.cellAt(1, 0), 100);
      expect(map.cellAt(0, 1), -1);
      expect(map.cellAt(5, 5), -1); // sinir disi
    });
  });

  group('TelemetryViewModel', () {
    test('robot_status / robot_pose / map mesajlarini ayristirir', () async {
      final socket = _FakeControlSocketService();
      final vm = TelemetryViewModel(socket);

      socket.emit(
        '{"type":"robot_status","online":true,"connection":"connected",'
        '"active_camera":"thermal","cameras":{"thermal":true},'
        '"active_recordings":{},"last_cmd":{"linear":0.2,"angular":0.0},'
        '"last_cmd_age":0.3}',
      );
      socket.emit('{"type":"robot_pose","x":1.2,"y":-0.4,"z":0.0,"yaw":1.57}');
      socket.emit('{"type":"map","width":2,"height":1,"resolution":0.05,'
          '"origin":{"x":-1.0,"y":-1.0},"data":[0,100]}');
      await Future<void>.delayed(Duration.zero);

      expect(vm.status.value?.online, isTrue);
      expect(vm.status.value?.isConnected, isTrue);
      expect(vm.status.value?.activeCamera, 'thermal');
      expect(vm.status.value?.lastLinear, 0.2);
      expect(vm.pose.value?.x, 1.2);
      expect(vm.pose.value?.yaw, 1.57);
      expect(vm.map.value?.cellAt(1, 0), 100);

      vm.dispose();
    });
  });
}
