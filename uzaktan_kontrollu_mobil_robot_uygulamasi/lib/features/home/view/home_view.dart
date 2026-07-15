import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/di/locator.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/layout/app_breakpoints.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/router/app_router_constants.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/viewmodel/camera_stream_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/capture_localization.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/viewmodel/capture_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/viewmodel/recording_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/control/viewmodel/control_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry/viewmodel/telemetry_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/models/dashboard_page_layout.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/models/dashboard_widget_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/home_localization.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/viewmodel/home_dashboard_layout_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/viewmodel/home_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/camera_stage_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/command_action_bar.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/robot_joystick_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/home_header_bar.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/navigation_sidebar.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/widgets/mobile_navigation_bar.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/telemetry_dashboard/widgets/dashboard_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/map/widgets/map_overview_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/media/widgets/media_gallery_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/media/viewmodel/media_gallery_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/profile/widgets/profile_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/robots/widgets/robot_list_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/models/robot_summary.dart';

/// Secilen robot icin canli kontrol ve operasyon panellerini gosteren ana sayfa.
class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    this.initialRobot,
  });

  final RobotSummary? initialRobot;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(
            AppLocator.robotService,
            initialRobot: initialRobot,
          )..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => ControlViewModel(AppLocator.controlSocketService),
        ),
        ChangeNotifierProvider(
          create: (_) => CameraStreamViewModel(AppLocator.cameraStreamService),
        ),
        ChangeNotifierProvider(
          create: (_) => TelemetryViewModel(AppLocator.controlSocketService),
        ),
        ChangeNotifierProvider(
          create: (_) => HomeDashboardLayoutViewModel(
            AppLocator.homeDashboardLayoutStorage,
          )..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => CaptureViewModel(
            AppLocator.captureRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RecordingViewModel(
            AppLocator.captureRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MediaGalleryViewModel(
            AppLocator.captureRepository,
          )..load(),
        ),
      ],
      child: const _HomeScreen(),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final layoutViewModel = context.watch<HomeDashboardLayoutViewModel>();
    final isTablet = AppBreakpoints.isTablet(context);
    final effectiveSidebarExpanded =
        viewModel.sidebarExpanded || layoutViewModel.isEditMode;

    void openCameraFullscreen() {
      int fullscreenMode = viewModel.selectedMode;
      final cameraVm = context.read<CameraStreamViewModel>();

      showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: context.l10n.cameraFullscreenBarrierLabel,
        barrierColor: Colors.black.withValues(alpha: 0.7),
        pageBuilder: (context, animation, secondaryAnimation) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return Scaffold(
                backgroundColor: Colors.black,
                body: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: ListenableBuilder(
                      listenable: cameraVm,
                      builder: (context, _) => CameraStagePanel(
                        modes: viewModel.cameraModes,
                        selectedMode: fullscreenMode,
                        streamUrl: cameraVm.currentStreamUrl,
                        connectionState: cameraVm.connectionState,
                        errorMessageKey: cameraVm.errorMessageKey,
                        reconnectToken: cameraVm.reconnectToken,
                        onStreamStateChanged: cameraVm.reportState,
                        onRetry: cameraVm.retry,
                        onModeSelected: (index) {
                          viewModel.selectMode(index);
                          cameraVm.selectById(viewModel.cameraModes[index]);
                          setDialogState(() => fullscreenMode = index);
                        },
                        isFullscreen: true,
                        onFullscreenTap: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    }

    if (viewModel.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (viewModel.errorMessageKey != null) {
      return Scaffold(
        body: Center(
          child: Text(context.l10n.homeDataLoadError),
        ),
      );
    }

    final mainContent = _MainContent(
      cameraModes: viewModel.cameraModes,
      selectedMode: viewModel.selectedMode,
      onModeSelected: viewModel.selectMode,
      selectedMenuIndex: viewModel.selectedMenuIndex,
      activeRobotName: viewModel.activeRobotName,
      selectedAction: viewModel.selectedAction,
      onActionSelected: viewModel.selectAction,
      robots: viewModel.robots,
      onRobotSelected: (robot) async {
        // Ayni robot ise sadece panele don.
        if (robot.name == viewModel.activeRobotName) {
          viewModel.selectRobot(robot);
          return;
        }
        // Farkli robot: once token + adres ayarla, sonra ekrani yeni robotla
        // bastan kur (ValueKey sayesinde VM'ler yeniden olusup yeni robota
        // baglanir). Boylece sadece isim degil baglanti da degisir.
        final ok = await viewModel.activateRobot(robot);
        if (ok && context.mounted) {
          // Adrese robot adini query olarak ekliyoruz: location degisince
          // go_router HomeView'i kesin olarak yeniden kurar (yeni baglanti).
          context.go(
            '${AppRouterConstants.homePath}?robot=${Uri.encodeComponent(robot.name)}',
            extra: robot,
          );
        }
      },
      onDeactivateRobot: viewModel.deactivateRobot,
      onCameraFullscreenTap: openCameraFullscreen,
      onLogout: () => context.go(AppRouterConstants.loginPath),
      tablet: isTablet,
    );
    final hiddenDashboardWidgets = layoutViewModel.activeLayout.widgets
        .where((item) {
          if (item.visible) {
            return false;
          }
          if (viewModel.selectedMenuIndex == 1) {
            return item.section == DashboardSection.topStatus ||
                item.section == DashboardSection.cameraModes ||
                item.section == DashboardSection.quickActions;
          }
          if (viewModel.selectedMenuIndex == 3) {
            return item.section == DashboardSection.mapTopStatus;
          }
          return false;
        })
        .toList()
      ..sort((left, right) {
        final sectionOrder =
            left.section.index.compareTo(right.section.index);
        return sectionOrder != 0
            ? sectionOrder
            : left.order.compareTo(right.order);
      });

    if (isTablet) {
      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NavigationSidebar(
              expanded: effectiveSidebarExpanded,
              selectedIndex: viewModel.selectedMenuIndex,
              onToggle: viewModel.toggleSidebar,
              onSelected: viewModel.selectMenu,
              onLogout: () => context.go(AppRouterConstants.loginPath),
              onDashboardEdit: layoutViewModel.enterEditMode,
              showDashboardEditButton:
                  viewModel.selectedMenuIndex == 1 ||
                  viewModel.selectedMenuIndex == 3,
              dashboardEditing: layoutViewModel.isEditMode,
              dashboardSaving: layoutViewModel.isSaving,
              hiddenDashboardWidgets: hiddenDashboardWidgets,
              onRestoreHiddenWidget: layoutViewModel.restoreWidget,
              onCancelDashboardEdit: layoutViewModel.cancelEditing,
              onResetDashboardEdit: layoutViewModel.resetDraftToDefault,
              onSaveDashboardEdit: layoutViewModel.saveEditing,
            ),
            Expanded(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: AppSpacing.lg,
                    top: 0,
                    bottom: 0,
                  ),
                  child: mainContent,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: AppBreakpoints.pagePadding(context),
          child: mainContent,
        ),
      ),
      bottomNavigationBar: MobileNavigationBar(
        selectedIndex: viewModel.selectedMenuIndex,
        onSelected: viewModel.selectMenu,
      ),
    );
  }
}

class _MainContent extends StatefulWidget {
  const _MainContent({
    required this.cameraModes,
    required this.selectedMode,
    required this.onModeSelected,
    required this.selectedMenuIndex,
    required this.activeRobotName,
    required this.selectedAction,
    required this.onActionSelected,
    required this.robots,
    required this.onRobotSelected,
    required this.onDeactivateRobot,
    required this.onCameraFullscreenTap,
    required this.onLogout,
    required this.tablet,
  });

  final List<String> cameraModes;
  final int selectedMode;
  final ValueChanged<int> onModeSelected;
  final int selectedMenuIndex;
  final String activeRobotName;
  final String selectedAction;
  final ValueChanged<String> onActionSelected;
  final List<RobotSummary> robots;
  final ValueChanged<RobotSummary> onRobotSelected;
  final Future<void> Function(String robotName) onDeactivateRobot;
  final VoidCallback onCameraFullscreenTap;
  final VoidCallback onLogout;
  final bool tablet;

  @override
  State<_MainContent> createState() => _MainContentState();
}

class _MainContentState extends State<_MainContent> {
  Future<void> _capturePhoto() async {
    final cameraVm = context.read<CameraStreamViewModel>();
    final captureViewModel = context.read<CaptureViewModel>();
    if (captureViewModel.isCapturing) return;

    _showCaptureProgress(context.l10n.captureInProgress);

    final success = await captureViewModel.requestCapture(cameraVm.selectedType);

    if (!mounted) {
      return;
    }

    if (success) {
      context.read<MediaGalleryViewModel>().load();
    }
    _showCaptureFeedback(
      success: success,
      title: success
          ? context.l10n.captureSavedTitle
          : context.l10n.captureFailedTitle,
      message: success
          ? context.l10n.captureSavedMessage
          : context.localizeCaptureError(captureViewModel.errorMessageKey),
    );
  }

  void _showCaptureProgress(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 60),
          content: Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(text),
            ],
          ),
        ),
      );
  }

  Future<void> _toggleRecording() async {
    final cameraVm = context.read<CameraStreamViewModel>();
    final recordingVm = context.read<RecordingViewModel>();
    if (recordingVm.isBusy) return;

    final wasRecording = recordingVm.isRecording;
    _showCaptureProgress(
      wasRecording ? context.l10n.recordStopping : context.l10n.recordStarting,
    );

    await recordingVm.toggle(cameraVm.selectedType);

    if (!mounted) return;

    if (recordingVm.errorMessageKey != null) {
      _showCaptureFeedback(
        success: false,
        title: context.l10n.recordError,
        message: context.localizeCaptureError(recordingVm.errorMessageKey),
      );
      return;
    }

    if (recordingVm.isRecording) {
      _showCaptureFeedback(
        success: true,
        title: context.l10n.recordStartedTitle,
        message: context.l10n.recordStartedMessage,
      );
    } else {
      context.read<MediaGalleryViewModel>().load();
      _showCaptureFeedback(
        success: true,
        title: context.l10n.recordSavedTitle,
        message: context.l10n.captureSavedMessage,
      );
    }
  }

  void _showCaptureFeedback({
    required bool success,
    required String title,
    required String message,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          duration: const Duration(seconds: 3),
          content: _CaptureFeedbackCard(
            success: success,
            title: title,
            message: message,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final layoutViewModel = context.watch<HomeDashboardLayoutViewModel>();
    final activeLayout = layoutViewModel.activeLayout;
    final cameraVm = context.watch<CameraStreamViewModel>();
    final recordingVm = context.watch<RecordingViewModel>();

    return Column(
      children: [
        if (widget.selectedMenuIndex == 1) ...[
          if (layoutViewModel.errorMessage != null) ...[
            _DashboardInfoBanner(
              text: context.l10n.dashboardLayoutLoadError,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          ListenableBuilder(
            listenable: context.read<TelemetryViewModel>().headerListenable,
            builder: (context, _) {
              final telemetry = context.read<TelemetryViewModel>();
              return HomeHeaderBar(
                robotName: widget.activeRobotName,
                connectionText: _liveConnectionText(context, telemetry),
                batteryText: _liveBatteryText(telemetry),
                speedText: _liveSpeedText(telemetry),
                lastAction: context.localizeAction(widget.selectedAction),
                visibleWidgetIds: _visibleWidgetIds(
                  activeLayout,
                  DashboardSection.topStatus,
                ),
                isEditing: layoutViewModel.isEditMode,
                onHideWidget: (widgetId) {
                  layoutViewModel.setWidgetVisibility(widgetId, false);
                },
                onReorder: (oldIndex, newIndex) {
                  layoutViewModel.reorderSection(
                    section: DashboardSection.topStatus,
                    oldIndex: oldIndex,
                    newIndex: newIndex,
                    visibleOnly: true,
                  );
                },
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Expanded(
          child: widget.selectedMenuIndex == 0
              ? DashboardPanel(
                  key: ValueKey(widget.activeRobotName),
                  robotName: widget.activeRobotName,
                )
              : widget.selectedMenuIndex == 2
                  ? ListenableBuilder(
                      listenable:
                          context.read<TelemetryViewModel>().headerListenable,
                      builder: (context, _) => RobotListPanel(
                        robots: widget.robots,
                        activeRobotName: widget.activeRobotName,
                        onSelectRobot: widget.onRobotSelected,
                        // Bagli robotun canli pili; diger robotlar "—".
                        activeBatteryPercent:
                            context.read<TelemetryViewModel>().batteryPercent,
                      ),
                    )
                  : widget.selectedMenuIndex == 3
                      ? ListenableBuilder(
                          listenable: context
                              .read<TelemetryViewModel>()
                              .headerListenable,
                          builder: (context, child) {
                            final telemetry =
                                context.read<TelemetryViewModel>();
                            return MapOverviewPanel(
                      robotName: widget.activeRobotName,
                      connectionText: _liveConnectionText(context, telemetry),
                      batteryText: _liveBatteryText(telemetry),
                      isEditing: layoutViewModel.isEditMode,
                      isPrimaryPanelFirst:
                          activeLayout.isMapPrimaryPanelFirst,
                      isCameraPrimary: activeLayout.isMapCameraPrimary,
                      onTogglePrimaryPanelPlacement:
                          layoutViewModel.toggleMapPanelPlacement,
                      onTogglePrimaryStage:
                          layoutViewModel.toggleMapPrimaryView,
                      visibleTopWidgetIds: _visibleWidgetIds(
                        activeLayout,
                        DashboardSection.mapTopStatus,
                      ),
                      onReorderTopWidgets: (oldIndex, newIndex) {
                        layoutViewModel.reorderSection(
                          section: DashboardSection.mapTopStatus,
                          oldIndex: oldIndex,
                          newIndex: newIndex,
                          visibleOnly: true,
                        );
                      },
                      onHideTopWidget: layoutViewModel.isEditMode
                          ? (widgetId) {
                              layoutViewModel.setWidgetVisibility(
                                widgetId,
                                false,
                              );
                            }
                          : null,
                            );
                          },
                        )
                  : widget.selectedMenuIndex == 4
                      ? const MediaGalleryPanel()
                      : widget.selectedMenuIndex == 5
                          ? ProfilePanel(
                              activeRobotName: widget.activeRobotName,
                              onLogout: widget.tablet ? null : widget.onLogout,
                            )
                          : widget.tablet
                              ? _buildTabletDashboard(context, activeLayout, layoutViewModel, cameraVm)
                              : _buildMobileDashboard(activeLayout, layoutViewModel, cameraVm),
        ),
        if (widget.selectedMenuIndex == 1) ...[
          const SizedBox(height: AppSpacing.md),
          if (recordingVm.isRecording) ...[
            _RecordingBanner(startedAt: recordingVm.startedAt),
            const SizedBox(height: AppSpacing.sm),
          ],
          CommandActionBar(
            selectedAction: widget.selectedAction,
            onActionSelected: widget.onActionSelected,
            onActionPressed: (actionId) {
              if (actionId == 'photo') {
                _capturePhoto();
              } else if (actionId == 'video') {
                _toggleRecording();
              }
            },
            visibleActionIds: _visibleWidgetIds(
              activeLayout,
              DashboardSection.quickActions,
            ),
            isEditing: layoutViewModel.isEditMode,
            onHideAction: (widgetId) {
              layoutViewModel.setWidgetVisibility(widgetId, false);
            },
            onReorderActions: (oldIndex, newIndex) {
              layoutViewModel.reorderSection(
                section: DashboardSection.quickActions,
                oldIndex: oldIndex,
                newIndex: newIndex,
                visibleOnly: true,
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildTabletDashboard(
    BuildContext context,
    DashboardPageLayout layout,
    HomeDashboardLayoutViewModel layoutViewModel,
    CameraStreamViewModel cameraVm,
  ) {
    final modeIds = _visibleWidgetIds(layout, DashboardSection.cameraModes);
    final selectedModeId = widget.cameraModes[widget.selectedMode];
    final visibleSelectedIndex = modeIds.indexOf(selectedModeId);
    final displaySelectedMode = modeIds.isEmpty
        ? 0
        : (visibleSelectedIndex >= 0 ? visibleSelectedIndex : 0);

    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: layout.isCameraOnLeft
          ? [
              Expanded(
                flex: 8,
                child: CameraStagePanel(
                  modes: modeIds,
                  selectedMode: displaySelectedMode,
                  streamUrl: cameraVm.currentStreamUrl,
                  connectionState: cameraVm.connectionState,
                  errorMessageKey: cameraVm.errorMessageKey,
                  reconnectToken: cameraVm.reconnectToken,
                  onStreamStateChanged: cameraVm.reportState,
                  onRetry: cameraVm.retry,
                  onModeSelected: (index) => _selectCameraMode(modeIds, index),
                  onFullscreenTap: widget.onCameraFullscreenTap,
                  isEditingModes: layoutViewModel.isEditMode,
                  onReorderModes: (oldIndex, newIndex) {
                    layoutViewModel.reorderSection(
                      section: DashboardSection.cameraModes,
                      oldIndex: oldIndex,
                      newIndex: newIndex,
                      visibleOnly: true,
                    );
                  },
                  onHideMode: layoutViewModel.isEditMode
                      ? (widgetId) {
                          layoutViewModel.setWidgetVisibility(widgetId, false);
                        }
                      : null,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 3,
                child: const RobotJoystickPanel(),
              ),
            ]
          : [
              Expanded(
                flex: 3,
                child: const RobotJoystickPanel(),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 8,
                child: CameraStagePanel(
                  modes: modeIds,
                  selectedMode: displaySelectedMode,
                  streamUrl: cameraVm.currentStreamUrl,
                  connectionState: cameraVm.connectionState,
                  errorMessageKey: cameraVm.errorMessageKey,
                  reconnectToken: cameraVm.reconnectToken,
                  onStreamStateChanged: cameraVm.reportState,
                  onRetry: cameraVm.retry,
                  onModeSelected: (index) => _selectCameraMode(modeIds, index),
                  onFullscreenTap: widget.onCameraFullscreenTap,
                  isEditingModes: layoutViewModel.isEditMode,
                  onReorderModes: (oldIndex, newIndex) {
                    layoutViewModel.reorderSection(
                      section: DashboardSection.cameraModes,
                      oldIndex: oldIndex,
                      newIndex: newIndex,
                      visibleOnly: true,
                    );
                  },
                  onHideMode: layoutViewModel.isEditMode
                      ? (widgetId) {
                          layoutViewModel.setWidgetVisibility(widgetId, false);
                        }
                      : null,
                ),
              ),
            ],
    );

    if (!layoutViewModel.isEditMode) {
      return row;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final swapLeft = layout.isCameraOnLeft
            ? (constraints.maxWidth * 0.73)
            : (constraints.maxWidth * 0.17);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: row),
            Positioned(
              left: swapLeft,
              top: (constraints.maxHeight / 2) - 20,
              child: Tooltip(
                message: context.l10n.dashboardSwapCameraJoystick,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppSpacing.rCard),
                    onTap: layoutViewModel.toggleCameraAndJoystickPlacement,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.dashboardEditSurface.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(AppSpacing.rCard),
                        border: Border.all(color: AppColors.dashboardEditBorder),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                            color: Colors.black.withValues(alpha: 0.22),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.swap_horiz_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMobileDashboard(
    DashboardPageLayout layout,
    HomeDashboardLayoutViewModel layoutViewModel,
    CameraStreamViewModel cameraVm,
  ) {
    final modeIds = _visibleWidgetIds(layout, DashboardSection.cameraModes);
    final selectedModeId = widget.cameraModes[widget.selectedMode];
    final visibleSelectedIndex = modeIds.indexOf(selectedModeId);
    final displaySelectedMode = modeIds.isEmpty
        ? 0
        : (visibleSelectedIndex >= 0 ? visibleSelectedIndex : 0);

    final cameraPanel = CameraStagePanel(
      modes: modeIds,
      selectedMode: displaySelectedMode,
      streamUrl: cameraVm.currentStreamUrl,
      connectionState: cameraVm.connectionState,
      errorMessageKey: cameraVm.errorMessageKey,
      reconnectToken: cameraVm.reconnectToken,
      onStreamStateChanged: cameraVm.reportState,
      onRetry: cameraVm.retry,
      onModeSelected: (index) => _selectCameraMode(modeIds, index),
      onFullscreenTap: widget.onCameraFullscreenTap,
      isEditingModes: layoutViewModel.isEditMode,
      onReorderModes: (oldIndex, newIndex) {
        layoutViewModel.reorderSection(
          section: DashboardSection.cameraModes,
          oldIndex: oldIndex,
          newIndex: newIndex,
          visibleOnly: true,
        );
      },
      onHideMode: layoutViewModel.isEditMode
          ? (widgetId) {
              layoutViewModel.setWidgetVisibility(widgetId, false);
            }
          : null,
    );

    // Mobilde dikey alan kisitli oldugundan sabit yukseklikli, kaydirilabilir
    // bir yerlesim kullaniriz: alan yetince tam dolar, yetmezse tasmaz/kayar.
    const joystickHeight = 420.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cameraHeight =
            (constraints.maxHeight - joystickHeight - AppSpacing.md)
                .clamp(220.0, 640.0);
        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: cameraHeight, child: cameraPanel),
              const SizedBox(height: AppSpacing.md),
              const SizedBox(
                height: joystickHeight,
                child: RobotJoystickPanel(),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Baglanti basligi: canli `robot_status` varsa "Bagli/Bagli Degil";
  /// backend verisi yoksa '-' (veri yok oldugu belli olsun, mock gosterilmez).
  String _liveConnectionText(
    BuildContext context,
    TelemetryViewModel telemetry,
  ) {
    final connected = telemetry.isRobotConnected;
    if (connected == null) return '-';
    return connected
        ? context.l10n.connectionConnected
        : context.l10n.connectionDisconnected;
  }

  /// Pil basligi: canli yuzde varsa onu, yoksa '-' (backend yok = veri yok).
  String _liveBatteryText(TelemetryViewModel telemetry) {
    final pct = telemetry.batteryPercent;
    return pct == null ? '-' : '%${pct.round()}';
  }

  /// Hiz basligi: canli olculen hiz varsa onu, yoksa '-' (backend yok = veri yok).
  String _liveSpeedText(TelemetryViewModel telemetry) {
    final speed = telemetry.linearSpeed;
    return speed == null ? '-' : '${speed.toStringAsFixed(2)} m/s';
  }

  /// Kamera modu chip'ine dokununca hem [HomeViewModel] secimini (chip vurgusu)
  /// hem de [CameraStreamViewModel] turunu (akis URL'si) tek noktadan senkronlar.
  void _selectCameraMode(List<String> modeIds, int visibleIndex) {
    final fullIndex = widget.cameraModes.indexOf(modeIds[visibleIndex]);
    widget.onModeSelected(fullIndex);
    context.read<CameraStreamViewModel>().selectById(widget.cameraModes[fullIndex]);
  }

  List<String> _visibleWidgetIds(
    DashboardPageLayout layout,
    DashboardSection section,
  ) {
    return layout
        .widgetsForSection(section)
        .where((item) => item.visible)
        .map((item) => item.widgetId)
        .toList();
  }
}

class _DashboardInfoBanner extends StatelessWidget {
  const _DashboardInfoBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.rCard),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.warning),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptureFeedbackCard extends StatelessWidget {
  const _CaptureFeedbackCard({
    required this.success,
    required this.title,
    required this.message,
  });

  final bool success;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final accent = success ? const Color(0xFF14B8A6) : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF071827),
        borderRadius: BorderRadius.circular(AppSpacing.rCard),
        border: Border.all(color: accent.withValues(alpha: 0.42)),
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            offset: const Offset(0, 10),
            color: Colors.black.withValues(alpha: 0.24),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              success ? Icons.check_circle_rounded : Icons.error_outline_rounded,
              color: accent,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kayit aktifken gosterilen kirmizi "REC + gecen sure" seridi.
class _RecordingBanner extends StatefulWidget {
  const _RecordingBanner({required this.startedAt});

  final DateTime? startedAt;

  @override
  State<_RecordingBanner> createState() => _RecordingBannerState();
}

class _RecordingBannerState extends State<_RecordingBanner> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _elapsed() {
    final start = widget.startedAt;
    if (start == null) return '00:00';
    final diff = DateTime.now().difference(start);
    final minutes = diff.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = diff.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = diff.inHours;
    return hours > 0
        ? '${hours.toString().padLeft(2, '0')}:$minutes:$seconds'
        : '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.rCard),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.40)),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: AppColors.error,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'REC ${_elapsed()}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              context.l10n.recordingHint,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
