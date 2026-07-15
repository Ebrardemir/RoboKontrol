import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/cache/hive_cache_manager.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/models/dashboard_page_layout.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/models/dashboard_widget_config.dart';

/// Anasayfa dashboard yerlesimini Hive uzerinde yukleyen ve saklayan servistir.
class HomeDashboardLayoutStorage {
  HomeDashboardLayoutStorage({
    HiveCacheManager<DashboardPageLayout>? cacheManager,
  }) : _cacheManager =
           cacheManager ??
           HiveCacheManager<DashboardPageLayout>(
             path: _boxName,
             fromJson: DashboardPageLayout.fromJson,
           );

  static const String pageId = 'home';
  static const String _boxName = 'home_dashboard_layouts';

  final HiveCacheManager<DashboardPageLayout> _cacheManager;

  bool _initialized = false;

  Future<DashboardPageLayout> loadLayout() async {
    await _ensureInitialized();
    final storedLayout = await _cacheManager.getItem(pageId);
    return storedLayout ?? defaultLayout;
  }

  Future<void> saveLayout(DashboardPageLayout layout) async {
    await _ensureInitialized();
    await _cacheManager.saveItem(layout);
  }

  DashboardPageLayout get defaultLayout {
    return const DashboardPageLayout(
      pageId: pageId,
      isCameraOnLeft: true,
      isMapPrimaryPanelFirst: true,
      isMapCameraPrimary: false,
      widgets: [
        DashboardWidgetConfig(
          widgetId: 'activeRobot',
          title: 'Aktif Robot',
          visible: true,
          order: 0,
          section: DashboardSection.topStatus,
          sizeType: DashboardWidgetSizeType.small,
        ),
        DashboardWidgetConfig(
          widgetId: 'connection',
          title: 'Baglanti',
          visible: true,
          order: 1,
          section: DashboardSection.topStatus,
          sizeType: DashboardWidgetSizeType.small,
        ),
        DashboardWidgetConfig(
          widgetId: 'battery',
          title: 'Batarya',
          visible: true,
          order: 2,
          section: DashboardSection.topStatus,
          sizeType: DashboardWidgetSizeType.small,
        ),
        DashboardWidgetConfig(
          widgetId: 'speed',
          title: 'Hiz',
          visible: true,
          order: 3,
          section: DashboardSection.topStatus,
          sizeType: DashboardWidgetSizeType.small,
        ),
        DashboardWidgetConfig(
          widgetId: 'lastAction',
          title: 'Son Aksiyon',
          visible: true,
          order: 4,
          section: DashboardSection.topStatus,
          sizeType: DashboardWidgetSizeType.small,
        ),
        DashboardWidgetConfig(
          widgetId: 'camera',
          title: 'Kamera',
          visible: true,
          order: 0,
          section: DashboardSection.main,
          sizeType: DashboardWidgetSizeType.large,
        ),
        DashboardWidgetConfig(
          widgetId: 'controlPanel',
          title: 'Joystick Kontrol',
          visible: true,
          order: 0,
          section: DashboardSection.side,
          sizeType: DashboardWidgetSizeType.large,
        ),
        DashboardWidgetConfig(
          widgetId: 'mapActiveRobot',
          title: 'Aktif Robot',
          visible: true,
          order: 0,
          section: DashboardSection.mapTopStatus,
          sizeType: DashboardWidgetSizeType.small,
        ),
        DashboardWidgetConfig(
          widgetId: 'mapConnection',
          title: 'Baglanti',
          visible: true,
          order: 1,
          section: DashboardSection.mapTopStatus,
          sizeType: DashboardWidgetSizeType.small,
        ),
        DashboardWidgetConfig(
          widgetId: 'mapBattery',
          title: 'Batarya',
          visible: true,
          order: 2,
          section: DashboardSection.mapTopStatus,
          sizeType: DashboardWidgetSizeType.small,
        ),
        DashboardWidgetConfig(
          widgetId: 'rgb',
          title: 'Canli Kamera (RGB)',
          visible: true,
          order: 0,
          section: DashboardSection.cameraModes,
          sizeType: DashboardWidgetSizeType.medium,
        ),
        DashboardWidgetConfig(
          widgetId: 'thermal',
          title: 'Termal Gorus',
          visible: true,
          order: 1,
          section: DashboardSection.cameraModes,
          sizeType: DashboardWidgetSizeType.medium,
        ),
        DashboardWidgetConfig(
          widgetId: 'night',
          title: 'Gece Gorusu',
          visible: true,
          order: 2,
          section: DashboardSection.cameraModes,
          sizeType: DashboardWidgetSizeType.medium,
        ),
        DashboardWidgetConfig(
          widgetId: 'depth',
          title: 'Derinlik Gorusu',
          visible: true,
          order: 3,
          section: DashboardSection.cameraModes,
          sizeType: DashboardWidgetSizeType.medium,
        ),
        DashboardWidgetConfig(
          widgetId: 'photo',
          title: 'Foto Cek',
          visible: true,
          order: 0,
          section: DashboardSection.quickActions,
          sizeType: DashboardWidgetSizeType.medium,
        ),
        DashboardWidgetConfig(
          widgetId: 'video',
          title: 'Video Kaydi',
          visible: true,
          order: 1,
          section: DashboardSection.quickActions,
          sizeType: DashboardWidgetSizeType.medium,
        ),
      ],
    );
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _cacheManager.init();
    _initialized = true;
  }
}
