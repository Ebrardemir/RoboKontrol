/// Dashboard uzerindeki tek bir widgetin gorunurluk, sira ve alan bilgisini tutar.
enum DashboardSection {
  topStatus,
  mapTopStatus,
  main,
  side,
  cameraModes,
  quickActions,
}

/// Widget kartinin destekledigi boyut varyasyonlarini tanimlar.
enum DashboardWidgetSizeType {
  small,
  medium,
  large,
}

/// Tekil dashboard widget ayarlarini tasiyan modeldir.
class DashboardWidgetConfig {
  const DashboardWidgetConfig({
    required this.widgetId,
    required this.title,
    required this.visible,
    required this.order,
    required this.section,
    required this.sizeType,
  });

  final String widgetId;
  final String title;
  final bool visible;
  final int order;
  final DashboardSection section;
  final DashboardWidgetSizeType sizeType;

  DashboardWidgetConfig copyWith({
    String? widgetId,
    String? title,
    bool? visible,
    int? order,
    DashboardSection? section,
    DashboardWidgetSizeType? sizeType,
  }) {
    return DashboardWidgetConfig(
      widgetId: widgetId ?? this.widgetId,
      title: title ?? this.title,
      visible: visible ?? this.visible,
      order: order ?? this.order,
      section: section ?? this.section,
      sizeType: sizeType ?? this.sizeType,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'widgetId': widgetId,
      'title': title,
      'visible': visible,
      'order': order,
      'section': section.name,
      'sizeType': sizeType.name,
    };
  }

  factory DashboardWidgetConfig.fromJson(Map<String, dynamic> json) {
    // Kayitli veri eski bir surumden gelirse, uygulama hata vermek yerine
    // en yakin varsayilan degerle acilmaya devam etsin.
    return DashboardWidgetConfig(
      widgetId: json['widgetId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      visible: json['visible'] as bool? ?? true,
      order: json['order'] as int? ?? 0,
      section: _parseSection(json['section'] as String?),
      sizeType: _parseSizeType(json['sizeType'] as String?),
    );
  }

  static DashboardSection _parseSection(String? rawValue) {
    return DashboardSection.values.cast<DashboardSection?>().firstWhere(
          (value) => value?.name == rawValue,
          orElse: () => DashboardSection.main,
        ) ??
        DashboardSection.main;
  }

  static DashboardWidgetSizeType _parseSizeType(String? rawValue) {
    return DashboardWidgetSizeType.values
            .cast<DashboardWidgetSizeType?>()
            .firstWhere(
              (value) => value?.name == rawValue,
              orElse: () => DashboardWidgetSizeType.medium,
            ) ??
        DashboardWidgetSizeType.medium;
  }
}
