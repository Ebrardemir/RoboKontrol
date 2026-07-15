import 'package:flutter/material.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/models/dashboard_page_layout.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/models/dashboard_widget_config.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/services/home_dashboard_layout_storage.dart';

/// Anasayfa dashboard yerlesimini yukler, duzenleme taslagini yonetir ve kaydeder.
class HomeDashboardLayoutViewModel extends ChangeNotifier {
  HomeDashboardLayoutViewModel(this._storage);

  final HomeDashboardLayoutStorage _storage;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isEditMode = false;
  String? _errorMessage;
  DashboardPageLayout? _savedLayout;
  DashboardPageLayout? _draftLayout;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isEditMode => _isEditMode;
  String? get errorMessage => _errorMessage;

  DashboardPageLayout get savedLayout => _savedLayout ?? _storage.defaultLayout;
  DashboardPageLayout get activeLayout =>
      _isEditMode ? draftLayout : savedLayout;
  DashboardPageLayout get draftLayout => _draftLayout ?? savedLayout;

  bool get hasUnsavedChanges =>
      _serializeLayout(draftLayout) != _serializeLayout(savedLayout);

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final layout = await _storage.loadLayout();
      _savedLayout = _normalizeLayout(_mergeWithDefaultLayout(layout));
      _draftLayout = null;
    } catch (_) {
      _savedLayout = _storage.defaultLayout;
      _draftLayout = null;
      _errorMessage = 'home_dashboard_layout_load_failed';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void enterEditMode() {
    _isEditMode = true;
    _draftLayout = _cloneLayout(savedLayout);
    _errorMessage = null;
    notifyListeners();
  }

  void cancelEditing() {
    _isEditMode = false;
    _draftLayout = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> saveEditing() async {
    if (!_isEditMode) return;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final normalizedDraft = _normalizeLayout(draftLayout);
      await _storage.saveLayout(normalizedDraft);
      _savedLayout = normalizedDraft;
      _draftLayout = null;
      _isEditMode = false;
    } catch (_) {
      _errorMessage = 'home_dashboard_layout_save_failed';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void resetDraftToDefault() {
    if (!_isEditMode) return;
    _draftLayout = _cloneLayout(_storage.defaultLayout);
    notifyListeners();
  }

  void setWidgetVisibility(String widgetId, bool visible) {
    if (!_isEditMode) return;
    _updateDraftWidget(
      widgetId,
      (item) => item.copyWith(visible: visible),
    );
  }

  void restoreWidget(String widgetId) {
    if (!_isEditMode) return;
    final current = draftLayout;
    final target = current.widgets.firstWhere((item) => item.widgetId == widgetId);
    final visibleCount = current.widgetsForSection(target.section)
        .where((item) => item.visible)
        .length;
    _updateDraftWidget(
      widgetId,
      (item) => item.copyWith(
        visible: true,
        order: visibleCount,
      ),
    );
  }

  void reorderSection({
    required DashboardSection section,
    required int oldIndex,
    required int newIndex,
    bool visibleOnly = false,
  }) {
    if (!_isEditMode) return;

    final current = draftLayout;
    final sectionWidgets = visibleOnly
        ? current.widgetsForSection(section).where((item) => item.visible).toList()
        : current.widgetsForSection(section);
    if (oldIndex < 0 || oldIndex >= sectionWidgets.length) return;
    if (newIndex < 0 || newIndex >= sectionWidgets.length) return;

    final movedWidgets = List<DashboardWidgetConfig>.from(sectionWidgets);
    final movedItem = movedWidgets.removeAt(oldIndex);
    movedWidgets.insert(newIndex, movedItem);

    final updatedWidgets = current.widgets.map((item) {
      if (item.section != section) return item;
      final updatedIndex = movedWidgets.indexWhere(
        (candidate) => candidate.widgetId == item.widgetId,
      );
      if (updatedIndex != -1) {
        return item.copyWith(order: updatedIndex);
      }
      if (!visibleOnly) return item;
      return item.copyWith(order: movedWidgets.length + item.order);
    }).toList();

    _draftLayout = current.copyWith(
      widgets: _normalizeWidgetOrder(updatedWidgets),
    );
    notifyListeners();
  }

  void toggleCameraAndJoystickPlacement() {
    if (!_isEditMode) return;
    _draftLayout = draftLayout.copyWith(
      isCameraOnLeft: !draftLayout.isCameraOnLeft,
    );
    notifyListeners();
  }

  void toggleMapPanelPlacement() {
    if (!_isEditMode) return;
    _draftLayout = draftLayout.copyWith(
      isMapPrimaryPanelFirst: !draftLayout.isMapPrimaryPanelFirst,
    );
    notifyListeners();
  }

  void toggleMapPrimaryView() {
    if (!_isEditMode) return;
    _draftLayout = draftLayout.copyWith(
      isMapCameraPrimary: !draftLayout.isMapCameraPrimary,
    );
    notifyListeners();
  }

  void _updateDraftWidget(
    String widgetId,
    DashboardWidgetConfig Function(DashboardWidgetConfig item) transform,
  ) {
    final current = draftLayout;
    final updatedWidgets = current.widgets.map((item) {
      if (item.widgetId != widgetId) return item;
      return transform(item);
    }).toList();

    _draftLayout = current.copyWith(
      widgets: _normalizeWidgetOrder(updatedWidgets),
    );
    notifyListeners();
  }

  DashboardPageLayout _normalizeLayout(DashboardPageLayout layout) {
    return layout.copyWith(
      widgets: _normalizeWidgetOrder(layout.widgets),
    );
  }

  DashboardPageLayout _mergeWithDefaultLayout(DashboardPageLayout layout) {
    final mergedWidgets = <DashboardWidgetConfig>[];
    final existingById = {
      for (final widget in layout.widgets) widget.widgetId: widget,
    };

    for (final defaultWidget in _storage.defaultLayout.widgets) {
      mergedWidgets.add(existingById[defaultWidget.widgetId] ?? defaultWidget);
    }

    for (final widget in layout.widgets) {
      if (mergedWidgets.any((item) => item.widgetId == widget.widgetId)) {
        continue;
      }
      mergedWidgets.add(widget);
    }

    return layout.copyWith(
      widgets: mergedWidgets,
      isCameraOnLeft: layout.isCameraOnLeft,
      isMapPrimaryPanelFirst: layout.isMapPrimaryPanelFirst,
      isMapCameraPrimary: layout.isMapCameraPrimary,
    );
  }

  List<DashboardWidgetConfig> _normalizeWidgetOrder(
    List<DashboardWidgetConfig> widgets,
  ) {
    final grouped = <DashboardSection, List<DashboardWidgetConfig>>{
      for (final section in DashboardSection.values) section: <DashboardWidgetConfig>[],
    };

    for (final widget in widgets) {
      grouped[widget.section]!.add(widget);
    }

    final normalized = <DashboardWidgetConfig>[];
    for (final section in DashboardSection.values) {
      final sectionWidgets = grouped[section]!
        ..sort((left, right) => left.order.compareTo(right.order));

      for (int index = 0; index < sectionWidgets.length; index++) {
        normalized.add(sectionWidgets[index].copyWith(order: index));
      }
    }

    return normalized;
  }

  DashboardPageLayout _cloneLayout(DashboardPageLayout layout) {
    return DashboardPageLayout(
      pageId: layout.pageId,
      isCameraOnLeft: layout.isCameraOnLeft,
      isMapPrimaryPanelFirst: layout.isMapPrimaryPanelFirst,
      isMapCameraPrimary: layout.isMapCameraPrimary,
      widgets: layout.widgets
          .map(
            (item) => item.copyWith(),
          )
          .toList(),
    );
  }

  String _serializeLayout(DashboardPageLayout layout) {
    final widgets = layout.widgets
        .map(
          (item) => [
            item.widgetId,
            item.title,
            item.visible,
            item.order,
            item.section.name,
            item.sizeType.name,
          ].join('|'),
        )
        .join('||');
    return '${layout.pageId}::${layout.isCameraOnLeft}::${layout.isMapPrimaryPanelFirst}::${layout.isMapCameraPrimary}::$widgets';
  }
}
