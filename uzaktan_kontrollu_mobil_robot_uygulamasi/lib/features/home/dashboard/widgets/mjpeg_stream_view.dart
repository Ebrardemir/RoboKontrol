import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/di/locator.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/service/camera_stream_service.dart';

/// MJPEG akisini cizen, kopmalarda otomatik yeniden baglanan ve baglanti
/// durumunu [onStateChanged] ile bildiren widget.
///
/// Ag isleri (HTTP + kare cozumleme) [CameraStreamService] tarafindadir; bu widget
/// abonelik yasam dongusunu (yeniden baglanma, kare-durmasi izleme) ve cizimi yonetir.
class MjpegStreamView extends StatefulWidget {
  const MjpegStreamView({
    super.key,
    required this.streamUrl,
    this.service,
    this.fit = BoxFit.cover,
    this.timeout = const Duration(seconds: 10),
    this.reconnectDelay = const Duration(seconds: 2),
    this.staleTimeout = const Duration(seconds: 8),
    this.reconnectToken = 0,
    this.onStateChanged,
    this.loadingBuilder,
    this.errorBuilder,
  });

  final String streamUrl;

  /// Akisi acan servis. Verilmezse [AppLocator.cameraStreamService] kullanilir.
  final CameraStreamService? service;
  final BoxFit fit;
  final Duration timeout;

  /// Kopma sonrasi yeniden baglanma bekleme suresi.
  final Duration reconnectDelay;

  /// Bu sure boyunca yeni kare gelmezse baglanti "donmus" sayilir ve yenilenir.
  final Duration staleTimeout;

  /// Disaridan yeniden baglanmayi tetiklemek icin jeton (degisince yeniden baglanir).
  final int reconnectToken;

  /// Baglanti durumu degistiginde cagrilir (connecting / live / error + hata anahtari).
  final void Function(CameraConnectionState state, String? errorKey)? onStateChanged;

  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? errorBuilder;

  @override
  State<MjpegStreamView> createState() => _MjpegStreamViewState();
}

class _MjpegStreamViewState extends State<MjpegStreamView> {
  final ValueNotifier<MemoryImage?> _imageNotifier =
      ValueNotifier<MemoryImage?>(null);
  final ValueNotifier<CameraConnectionState> _stateNotifier =
      ValueNotifier<CameraConnectionState>(CameraConnectionState.connecting);

  late final CameraStreamService _service;
  StreamSubscription<Uint8List>? _streamSub;
  Timer? _reconnectTimer;
  Timer? _watchdog;
  DateTime? _lastFrameAt;
  bool _live = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AppLocator.cameraStreamService;
    _watchdog = Timer.periodic(const Duration(seconds: 1), (_) => _checkStale());
    _connect();
  }

  @override
  void didUpdateWidget(covariant MjpegStreamView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.streamUrl != widget.streamUrl ||
        oldWidget.reconnectToken != widget.reconnectToken) {
      _imageNotifier.value = null;
      _connect();
    }
  }

  void _connect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _streamSub?.cancel();
    _live = false;
    _lastFrameAt = null;
    _setState(CameraConnectionState.connecting);

    _streamSub = _service.openStream(widget.streamUrl, timeout: widget.timeout).listen(
      (frame) {
        _lastFrameAt = DateTime.now();
        _imageNotifier.value = MemoryImage(frame);
        if (!_live) {
          _live = true;
          _setState(CameraConnectionState.live);
        }
      },
      onError: (Object error, StackTrace _) {
        _handleDisconnect(_errorKeyFrom(error));
      },
      onDone: () => _handleDisconnect('camera_stream_failed'),
      cancelOnError: true,
    );
  }

  void _handleDisconnect(String errorKey) {
    _live = false;
    _streamSub?.cancel();
    _streamSub = null;
    _setState(CameraConnectionState.error, errorKey);
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(widget.reconnectDelay, () {
      if (mounted) _connect();
    });
  }

  void _checkStale() {
    if (!_live || _lastFrameAt == null) return;
    if (DateTime.now().difference(_lastFrameAt!) > widget.staleTimeout) {
      _handleDisconnect('camera_stream_stale');
    }
  }

  String _errorKeyFrom(Object error) {
    if (error is CameraStreamException) return error.messageKey;
    return 'camera_stream_failed';
  }

  void _setState(CameraConnectionState state, [String? errorKey]) {
    _stateNotifier.value = state;
    final callback = widget.onStateChanged;
    if (callback != null) {
      // notifyListeners'i build sirasinda tetiklememek icin kareye erteliyoruz.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) callback(state, errorKey);
      });
    }
  }

  @override
  void dispose() {
    _reconnectTimer?.cancel();
    _watchdog?.cancel();
    _streamSub?.cancel();
    _imageNotifier.dispose();
    _stateNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<MemoryImage?>(
      valueListenable: _imageNotifier,
      builder: (context, image, child) {
        if (image != null) {
          // Kare varsa goster (yeniden baglanirken son kare gorunur; durum
          // gostergesi/retry'i ust katman CameraStagePanel saglar).
          return Image(
            image: image,
            fit: widget.fit,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
          );
        }

        return ValueListenableBuilder<CameraConnectionState>(
          valueListenable: _stateNotifier,
          builder: (context, state, child) {
            if (state == CameraConnectionState.error) {
              return widget.errorBuilder?.call(context) ??
                  const SizedBox.shrink();
            }
            return widget.loadingBuilder?.call(context) ??
                const Center(child: CircularProgressIndicator());
          },
        );
      },
    );
  }
}
