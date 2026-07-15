import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/control/viewmodel/control_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/home_localization.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/control_panel.dart';

/// Paylasilan [ControlViewModel]'e bagli **gercek** joystick paneli.
///
/// Hem Anasayfa hem de Lidar/Harita sayfasinda ayni kontrol kullanilir; durum,
/// komut ve `cmd_ack` geri bildirimi VM'den gelir. Acil STOP -> [ControlViewModel.emergencyStop].
class RobotJoystickPanel extends StatelessWidget {
  const RobotJoystickPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ControlViewModel>();
    final applied = vm.appliedCommand;

    return ControlPanel(
      direction: context.localizeDirection(vm.directionKey),
      connectionLabel: context.localizeConnectionStatus(vm.connectionStatusKey),
      commandText: context.l10n.controlCommandSummary(
        vm.lastCommand.linear.toStringAsFixed(2),
        vm.lastCommand.angular.toStringAsFixed(2),
      ),
      ackText: applied == null
          ? null
          : context.l10n.controlAck(
              applied.linear.toStringAsFixed(2),
              applied.angular.toStringAsFixed(2),
            ),
      // Once backend'in dogrudan dondurdugu hata (orn. sarj kilidi), yoksa
      // yerel hata anahtarinin cevirisi.
      errorMessage: vm.commandError ??
          (vm.errorMessageKey == null
              ? null
              : context.localizeControlError(vm.errorMessageKey!)),
      onJoystickStart: vm.startControl,
      onJoystickChanged: vm.updateJoystick,
      onJoystickReleased: vm.stopControl,
      onEmergencyStop: vm.emergencyStop,
    );
  }
}
