import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/layout/app_breakpoints.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/models/dashboard_data.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/viewmodel/dashboard_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/robot_status.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/model/sensor_status.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/viewmodel/telemetry_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/battery_system_card.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/camera_preview_card.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/connection_metrics_card.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/imu_card.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/map_preview_card.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/motion_status_card.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/robot_status_card.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/sensor_status_section.dart';

/// Anasayfa kabugundaki "Dashboard" sekmesinin icerigi.
///
/// Kendi sidebar/scaffold'u yoktur; [HomeView] icindeki icerik alanina
/// gomulur. Verisi su an mock kaynaktan ([DashboardViewModel]) gelir.
class DashboardPanel extends StatelessWidget {
  const DashboardPanel({super.key, required this.robotName});

  final String robotName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardViewModel(robotName: robotName)..load(),
      child: const _DashboardPanelBody(),
    );
  }
}

class _DashboardPanelBody extends StatelessWidget {
  const _DashboardPanelBody();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<DashboardViewModel>();
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Mock taban + canlı `robot_status` + `sensor_status` (varsa) ile birleştir.
    final telemetry = context.read<TelemetryViewModel>();
    return ValueListenableBuilder<RobotStatus?>(
      valueListenable: telemetry.status,
      builder: (context, status, _) {
        return ValueListenableBuilder<SensorStatus?>(
          valueListenable: telemetry.sensorStatus,
          builder: (context, sensors, _) {
            var data = viewModel.data;
            if (status != null) data = data.withTelemetry(status);
            if (sensors != null) data = data.withSensorStatus(sensors);
            return _buildCards(context, data);
          },
        );
      },
    );
  }

  Widget _buildCards(BuildContext context, DashboardData data) {
    final cards = <Widget>[
      RobotStatusCard(data: data.robotStatus),
      ConnectionMetricsCard(data: data.connectionMetrics),
      BatterySystemCard(data: data.batterySystem),
      const CameraPreviewCard(),
      const MapPreviewCard(),
      SensorStatusSection(sensors: data.sensors),
      // IMU karti ve hemen altinda hareket durumu (ayni kolonda).
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ImuCard(),
          const SizedBox(height: AppSpacing.cardGap),
          MotionStatusCard(data: data.motion),
        ],
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnCount = constraints.maxWidth >= AppBreakpoints.desktop
            ? 3
            : constraints.maxWidth >= AppBreakpoints.tablet
                ? 2
                : 1;
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: columnCount == 1
              ? _SingleColumn(cards: cards)
              : _MultiColumn(cards: cards, columnCount: columnCount),
        );
      },
    );
  }
}

class _SingleColumn extends StatelessWidget {
  const _SingleColumn({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < cards.length; i++) ...[
          cards[i],
          if (i != cards.length - 1) const SizedBox(height: AppSpacing.cardGap),
        ],
      ],
    );
  }
}

class _MultiColumn extends StatelessWidget {
  const _MultiColumn({required this.cards, required this.columnCount});

  final List<Widget> cards;
  final int columnCount;

  @override
  Widget build(BuildContext context) {
    final columns = List.generate(columnCount, (_) => <Widget>[]);
    for (int i = 0; i < cards.length; i++) {
      columns[i % columnCount].add(cards[i]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int c = 0; c < columnCount; c++) ...[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < columns[c].length; i++) ...[
                  columns[c][i],
                  if (i != columns[c].length - 1)
                    const SizedBox(height: AppSpacing.cardGap),
                ],
              ],
            ),
          ),
          if (c != columnCount - 1) const SizedBox(width: AppSpacing.gridGap),
        ],
      ],
    );
  }
}
