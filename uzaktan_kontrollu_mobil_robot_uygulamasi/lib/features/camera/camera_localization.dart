import 'package:flutter/widgets.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/model/camera_type.dart';

/// Kamera turunu secili dile cevirir (mevcut cameraMode* l10n anahtarlarini kullanir).
extension CameraLocalizationX on BuildContext {
  String localizeCameraType(CameraType type) {
    switch (type) {
      case CameraType.rgb:
        return l10n.cameraModeRgb;
      case CameraType.thermal:
        return l10n.cameraModeThermal;
      case CameraType.night:
        return l10n.cameraModeNight;
      case CameraType.depth:
        return l10n.cameraModeDepth;
    }
  }
}
