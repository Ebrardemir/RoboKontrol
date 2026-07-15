import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/cache/cache_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/models/dashboard_widget_config.dart';

/// Tek bir sayfanin dashboard yerlesim bilgisini saklayan ana modeldir.
class DashboardPageLayout with CacheModel {
  const DashboardPageLayout({
    required this.pageId,
    required this.widgets,
    required this.isCameraOnLeft,
    required this.isMapPrimaryPanelFirst,
    required this.isMapCameraPrimary,
  });

  final String pageId;
  final List<DashboardWidgetConfig> widgets;
  final bool isCameraOnLeft;
  final bool isMapPrimaryPanelFirst;
  final bool isMapCameraPrimary;

  @override
  String get id => pageId;

  DashboardPageLayout copyWith({
    String? pageId,
    List<DashboardWidgetConfig>? widgets,
    bool? isCameraOnLeft,
    bool? isMapPrimaryPanelFirst,
    bool? isMapCameraPrimary,
  }) {
    return DashboardPageLayout(
      pageId: pageId ?? this.pageId,
      widgets: widgets ?? this.widgets,
      isCameraOnLeft: isCameraOnLeft ?? this.isCameraOnLeft,
      isMapPrimaryPanelFirst:
          isMapPrimaryPanelFirst ?? this.isMapPrimaryPanelFirst,
      isMapCameraPrimary: isMapCameraPrimary ?? this.isMapCameraPrimary,
    );
  }

  List<DashboardWidgetConfig> widgetsForSection(DashboardSection section) {
    final filtered = widgets.where((item) => item.section == section).toList();
    filtered.sort((left, right) => left.order.compareTo(right.order));
    return filtered;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'pageId': pageId,
      'widgets': widgets.map((item) => item.toJson()).toList(),
      'isCameraOnLeft': isCameraOnLeft,
      'isMapPrimaryPanelFirst': isMapPrimaryPanelFirst,
      'isMapCameraPrimary': isMapCameraPrimary,
    };
  }

  factory DashboardPageLayout.fromJson(Map<String, dynamic> json) {
    final rawWidgets = json['widgets'] as List<dynamic>? ?? const [];
    return DashboardPageLayout(
      pageId: json['pageId'] as String? ?? '',
      widgets: rawWidgets
          .map(
            (item) => DashboardWidgetConfig.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      isCameraOnLeft: json['isCameraOnLeft'] as bool? ?? true,
      isMapPrimaryPanelFirst:
          json['isMapPrimaryPanelFirst'] as bool? ?? true,
      isMapCameraPrimary: json['isMapCameraPrimary'] as bool? ?? false,
    );
  }
}
