import 'package:flutter/widgets.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/models/dashboard_data.dart';

/// Dashboard ekranindaki enum tabanli mock verileri secili dile cevirir.
extension DashboardLocalizationX on BuildContext {
  String localizeCameraType(DashboardCameraType type) {
    switch (type) {
      case DashboardCameraType.rgb:
        return l10n.dashboardCameraRgb;
      case DashboardCameraType.depth:
        return l10n.dashboardCameraDepth;
      case DashboardCameraType.night:
        return l10n.dashboardCameraNight;
      case DashboardCameraType.thermal:
        return l10n.dashboardCameraThermal;
    }
  }

  String localizeSensorType(DashboardSensorType type) {
    switch (type) {
      case DashboardSensorType.lidar:
        return l10n.dashboardSensorLidar;
      case DashboardSensorType.rgbCamera:
        return l10n.dashboardSensorRgb;
      case DashboardSensorType.depthCamera:
        return l10n.dashboardSensorDepth;
      case DashboardSensorType.nightVisionCamera:
        return l10n.dashboardSensorNight;
      case DashboardSensorType.thermalCamera:
        return l10n.dashboardSensorThermal;
      case DashboardSensorType.battery:
        return l10n.dashboardSensorBattery;
      case DashboardSensorType.temperature:
        return l10n.dashboardSensorTemperature;
      case DashboardSensorType.encoder:
        return l10n.dashboardSensorEncoder;
      case DashboardSensorType.speed:
        return l10n.dashboardSensorSpeed;
      case DashboardSensorType.wheelRotation:
        return l10n.dashboardSensorWheel;
      case DashboardSensorType.heading:
        return l10n.dashboardSensorHeading;
    }
  }

  String localizeSensorState(DashboardSensorState state) {
    switch (state) {
      case DashboardSensorState.online:
        return l10n.dashboardSensorStateOnline;
      case DashboardSensorState.offline:
        return l10n.dashboardSensorStateOffline;
      case DashboardSensorState.warning:
        return l10n.dashboardSensorStateWarning;
    }
  }

  String localizeDashboardDirection(DashboardDirection direction) {
    switch (direction) {
      case DashboardDirection.center:
        return l10n.directionCenter;
      case DashboardDirection.forward:
        return l10n.directionForward;
      case DashboardDirection.backward:
        return l10n.directionBackward;
      case DashboardDirection.left:
        return l10n.directionLeft;
      case DashboardDirection.right:
        return l10n.directionRight;
      case DashboardDirection.forwardLeft:
        return l10n.directionForwardLeft;
      case DashboardDirection.forwardRight:
        return l10n.directionForwardRight;
      case DashboardDirection.backwardLeft:
        return l10n.directionBackwardLeft;
      case DashboardDirection.backwardRight:
        return l10n.directionBackwardRight;
    }
  }
}
