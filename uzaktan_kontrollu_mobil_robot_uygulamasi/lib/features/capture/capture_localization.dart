import 'package:flutter/widgets.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';

/// Fotograf cekme hatalarini (`SnapshotException.messageKey`) secili dile cevirir.
extension CaptureLocalizationX on BuildContext {
  String localizeCaptureError(String? key) {
    switch (key) {
      case 'capture_timeout':
        return l10n.captureErrorTimeout;
      case 'capture_server_error':
      case 'capture_download_failed':
      case 'capture_bad_response':
      case 'capture_bad_url':
        return l10n.captureErrorServer;
      case 'capture_network_error':
      default:
        return l10n.captureErrorNetwork;
    }
  }
}
