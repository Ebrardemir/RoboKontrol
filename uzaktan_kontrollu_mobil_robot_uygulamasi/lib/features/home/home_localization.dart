import 'package:flutter/widgets.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/models/robot_summary.dart';

extension HomeLocalizationX on BuildContext {
  String localizeAction(String actionId) {
    switch (actionId) {
      case 'photo':
        return l10n.actionPhoto;
      case 'video':
        return l10n.actionVideo;
      default:
        return actionId;
    }
  }

  String localizeCameraMode(String modeId) {
    switch (modeId) {
      case 'rgb':
        return l10n.cameraModeRgb;
      case 'thermal':
        return l10n.cameraModeThermal;
      case 'night':
        return l10n.cameraModeNight;
      case 'depth':
        return l10n.cameraModeDepth;
      default:
        return modeId;
    }
  }

  String localizeDirection(String directionKey) {
    switch (directionKey) {
      case 'forward':
        return l10n.directionForward;
      case 'backward':
        return l10n.directionBackward;
      case 'right':
        return l10n.directionRight;
      case 'left':
        return l10n.directionLeft;
      case 'forward_right':
        return l10n.directionForwardRight;
      case 'forward_left':
        return l10n.directionForwardLeft;
      case 'backward_right':
        return l10n.directionBackwardRight;
      case 'backward_left':
        return l10n.directionBackwardLeft;
      case 'center':
      default:
        return l10n.directionCenter;
    }
  }

  String localizeConnectionStatus(String statusKey) {
    switch (statusKey) {
      case 'connecting':
        return l10n.connectionConnecting;
      case 'connected':
        return l10n.connectionConnected;
      case 'error':
        return l10n.connectionError;
      case 'disconnected':
      default:
        return l10n.connectionDisconnected;
    }
  }

  String localizeControlError(String errorKey) {
    switch (errorKey) {
      case 'socket_failed':
        return l10n.controlErrorSocketFailed;
      case 'stop_failed':
        return l10n.controlErrorStopFailed;
      case 'send_failed':
        return l10n.controlErrorSendFailed;
      default:
        return errorKey;
    }
  }

  String localizeRobotStatus(RobotStatus status) {
    switch (status) {
      case RobotStatus.active:
        return l10n.robotStatusActive;
      case RobotStatus.ready:
        return l10n.robotStatusReady;
      case RobotStatus.maintenance:
        return l10n.robotStatusMaintenance;
      case RobotStatus.inactive:
        return l10n.robotStatusInactive;
    }
  }

  String localizeRobotConnection(RobotConnection connection) {
    switch (connection) {
      case RobotConnection.stable:
        return l10n.robotConnectionStable;
      case RobotConnection.local:
        return l10n.robotConnectionLocal;
      case RobotConnection.limited:
        return l10n.robotConnectionLimited;
    }
  }
}
