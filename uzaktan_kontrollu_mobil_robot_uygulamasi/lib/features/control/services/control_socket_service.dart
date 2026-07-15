import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/control/models/motion_command.dart';

abstract class ControlSocketService {
  bool get isConnected;
  Stream<Object?> get messages;

  Future<void> connect(String url);
  void send(MotionCommand command);
  Future<void> disconnect();
}

class WebSocketControlSocketService implements ControlSocketService {
  WebSocketChannel? _channel;
  StreamSubscription<Object?>? _subscription;
  final StreamController<Object?> _messageController =
      StreamController<Object?>.broadcast();

  @override
  bool get isConnected => _channel != null;

  @override
  Stream<Object?> get messages => _messageController.stream;

  @override
  Future<void> connect(String url) async {
    if (isConnected) {
      return;
    }

    // ngrok ücretsiz tüneli WS upgrade'inde tarayıcı uyarı sayfası döndürebilir;
    // bu başlık onu atlatır (HTTP istekleriyle tutarlı).
    debugPrint('WS baglaniliyor -> $url');
    final channel = IOWebSocketChannel.connect(
      Uri.parse(url),
      headers: const {'ngrok-skip-browser-warning': 'true'},
    );

    // Baglanti gercekten kurulana kadar bekle. Kurulamazsa (connection refused
    // vb.) hatayi BURADA yakalayip cagiran tarafa firlatiriz; boylece
    // "Unhandled Exception" olarak uygulamaya tasmaz.
    try {
      await channel.ready;
    } catch (e) {
      debugPrint('WS baglanti kurulamadi: $e');
      await channel.sink.close();
      throw StateError('WS baglanti kurulamadi: $e');
    }

    _channel = channel;
    _subscription = channel.stream.listen(
      (data) {
        // Ilk mesaj geldiyse baglanti basarili demektir.
        _messageController.add(data);
      },
      onError: (Object e, StackTrace st) {
        debugPrint('WS HATA: $e');
        _messageController.addError(e, st);
      },
      onDone: () {
        debugPrint('WS kapandi. closeCode=${channel.closeCode} '
            'reason=${channel.closeReason}');
        _channel = null;
      },
      cancelOnError: false,
    );
  }

  @override
  void send(MotionCommand command) {
    final channel = _channel;
    if (channel == null) {
      throw StateError('WebSocket baglantisi acik degil.');
    }

    channel.sink.add(jsonEncode(command.toJson()));
  }

  @override
  Future<void> disconnect() async {
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
  }
}
