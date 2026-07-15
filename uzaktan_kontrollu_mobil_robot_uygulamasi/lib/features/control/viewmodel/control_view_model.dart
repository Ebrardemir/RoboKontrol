import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/config/app_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/control/models/motion_command.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/control/services/control_socket_service.dart';

class ControlViewModel extends ChangeNotifier {
  ControlViewModel(
    this._socketService, {
    this.maxLinearSpeed = 0.70,
    this.maxAngularSpeed = 1.0,
    this.linearDeadZone = 0.20,
    this.angularDeadZone = 0.20,
    this.sendInterval = const Duration(milliseconds: 100),
  }) {
    _messageSub = _socketService.messages.listen(
      _handleMessage,
      onError: (Object _) {
        // Soket hatasi (orn. baglanti reddedildi) → sessizce isaretlenir;
        // yakalanmazsa "Unhandled Exception" olarak uygulamayi cokertirdi.
        _connectionStatusKey = 'error';
        _errorMessageKey = 'socket_failed';
        notifyListeners();
      },
    );
  }

  final ControlSocketService _socketService;
  final double maxLinearSpeed;
  final double maxAngularSpeed;
  final double linearDeadZone;
  final double angularDeadZone;
  final Duration sendInterval;



  Timer? _sendTimer;
  StreamSubscription<Object?>? _messageSub;
  Offset _joystickInput = Offset.zero;
  MotionCommand _lastCommand = MotionCommand.stop();
  MotionCommand? _appliedCommand;
  String? _ackStatus;
  String? _commandError;
  String _connectionStatusKey = 'disconnected';
  String? _errorMessageKey;
  bool _isSending = false;

  Offset get joystickInput => _joystickInput;
  MotionCommand get lastCommand => _lastCommand;

  /// Backend'in `cmd_ack` ile bildirdigi, robota uygulanan son komut (yoksa null).
  MotionCommand? get appliedCommand => _appliedCommand;

  /// Son `cmd_ack` durumu (orn. 'ok').
  String? get ackStatus => _ackStatus;

  /// Backend hareketi reddederse gelen aciklama (orn. sarj kilidi). Zaten
  /// Turkce/insan-okunur metindir; oldugu gibi gosterilir.
  String? get commandError => _commandError;
  String get connectionStatusKey => _connectionStatusKey;
  String? get errorMessageKey => _errorMessageKey;
  bool get isSending => _isSending;
  bool get isConnected => _socketService.isConnected;

  Future<void> startControl() async {
    _errorMessageKey = null;

    if (!_socketService.isConnected) {
      _connectionStatusKey = 'connecting';
      notifyListeners();

      try {
        await _socketService.connect(AppConfig.wsUrl);
      } catch (_) {
        _connectionStatusKey = 'error';
        _errorMessageKey = 'socket_failed';
        notifyListeners();
        return;
      }
    }

    // Soket telemetri tarafindan zaten baglanmis olabilir; bu durumda yukaridaki
    // blok atlanir. Bu yuzden bagli durumunu HER ZAMAN burada isaretliyoruz.
    _connectionStatusKey = 'connected';
    _isSending = true;
    _ensureTimer();
    notifyListeners();
  }

  void updateJoystick(Offset normalizedOffset) {
    _joystickInput = Offset(
      normalizedOffset.dx.clamp(-1.0, 1.0),
      normalizedOffset.dy.clamp(-1.0, 1.0),
    );
    _lastCommand = _mapToCommand(_joystickInput);

    if (_isSending) {
      _sendCurrentCommand();
    }

    notifyListeners();
  }

  Future<void> stopControl() async {
    _sendTimer?.cancel();
    _sendTimer = null;
    _isSending = false;
    _joystickInput = Offset.zero;
    _lastCommand = MotionCommand.stop();

    if (_socketService.isConnected) {
      try {
        _socketService.send(_lastCommand);
      } catch (_) {
        _errorMessageKey = 'stop_failed';
      }
    }

    notifyListeners();
  }

  /// Acil durdurma. Joystick birakmaktan farkli olarak, **bagli degilse once
  /// baglanir** ve ardindan `{linear:0, angular:0}` komutunu gonderir; boylece
  /// dur komutunun robota ulasmasi garanti altina alinir.
  Future<void> emergencyStop() async {
    _errorMessageKey = null;

    if (!_socketService.isConnected) {
      _connectionStatusKey = 'connecting';
      notifyListeners();
      try {
        await _socketService.connect(AppConfig.wsUrl);
      } catch (_) {
        _connectionStatusKey = 'error';
        _errorMessageKey = 'stop_failed';
        notifyListeners();
        return;
      }
    }

    _connectionStatusKey = 'connected';
    _sendTimer?.cancel();
    _sendTimer = null;
    _isSending = false;
    _joystickInput = Offset.zero;
    _lastCommand = MotionCommand.stop();

    try {
      _socketService.send(_lastCommand);
    } catch (_) {
      _errorMessageKey = 'stop_failed';
    }
    notifyListeners();
  }

  /// Backend'den gelen mesajlari isler. Su an `cmd_ack` (komut onayi) destekli:
  /// `{ "type": "cmd_ack", "status": "ok", "linear": .., "angular": .. }`.
  void _handleMessage(Object? raw) {
    // Herhangi bir mesaj geldiyse WS bagli demektir (telemetri ayni soketi
    // kullanir). Joystick'e dokunmadan da "Bagli" gostermek icin isaretle.
    if (_connectionStatusKey != 'connected') {
      _connectionStatusKey = 'connected';
      _errorMessageKey = null;
      notifyListeners();
    }

    Map<String, dynamic>? data;
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) data = decoded;
      } catch (_) {
        return;
      }
    } else if (raw is Map<String, dynamic>) {
      data = raw;
    }
    if (data == null) return;

    if (data['type'] == 'cmd_ack') {
      _ackStatus = data['status'] as String?;
      // Sarj kilidi vb.: backend status:"error" + Turkce aciklama doner.
      _commandError =
          _ackStatus == 'error' ? data['message'] as String? : null;
      final linear = (data['linear'] as num?)?.toDouble();
      final angular = (data['angular'] as num?)?.toDouble();
      if (linear != null && angular != null) {
        _appliedCommand = MotionCommand(linear: linear, angular: angular);
      }
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    await stopControl();
    await _socketService.disconnect();
    _connectionStatusKey = 'disconnected';
    notifyListeners();
  }

  String get directionKey {
    final effectiveInput = _applyDeadZones(_joystickInput);
    final dx = effectiveInput.dx;
    final dy = effectiveInput.dy;

    if (effectiveInput.distance < 0.12) return 'center';
    if (dy < -0.45 && dx.abs() < 0.30) return 'forward';
    if (dy > 0.45 && dx.abs() < 0.30) return 'backward';
    if (dx > 0.45 && dy.abs() < 0.30) return 'right';
    if (dx < -0.45 && dy.abs() < 0.30) return 'left';
    if (dy < 0 && dx > 0) return 'forward_right';
    if (dy < 0 && dx < 0) return 'forward_left';
    if (dy > 0 && dx > 0) return 'backward_right';
    return 'backward_left';
  }

  MotionCommand _mapToCommand(Offset input) {
    final effectiveInput = _applyDeadZones(input);
    final linear = _roundToTwoDecimals(-effectiveInput.dy * maxLinearSpeed);
    final angular = _roundToTwoDecimals(-effectiveInput.dx * maxAngularSpeed);

    return MotionCommand(
      linear: linear,
      angular: angular,
    );
  }

  Offset _applyDeadZones(Offset input) {
    return Offset(
      _applyAxisDeadZone(input.dx, angularDeadZone),
      _applyAxisDeadZone(input.dy, linearDeadZone),
    );
  }

  double _applyAxisDeadZone(double value, double deadZone) {
    final absoluteValue = value.abs();
    if (absoluteValue <= deadZone) {
      return 0;
    }

    final normalizedValue = (absoluteValue - deadZone) / (1 - deadZone);
    return value.sign * normalizedValue.clamp(0.0, 1.0);
  }

  double _roundToTwoDecimals(double value) {
    return (value * 100).roundToDouble() / 100;
  }

  void _ensureTimer() {
    _sendTimer ??= Timer.periodic(sendInterval, (_) {
      _sendCurrentCommand();
    });
  }

  void _sendCurrentCommand() {
    if (!_socketService.isConnected) {
      return;
    }

    try {
      _socketService.send(_lastCommand);
      _errorMessageKey = null;
    } catch (_) {
      _connectionStatusKey = 'error';
      _errorMessageKey = 'send_failed';
      _sendTimer?.cancel();
      _sendTimer = null;
      _isSending = false;
    }
  }

  @override
  void dispose() {
    _sendTimer?.cancel();
    unawaited(_messageSub?.cancel());
    unawaited(_socketService.disconnect());
    super.dispose();
  }
}
