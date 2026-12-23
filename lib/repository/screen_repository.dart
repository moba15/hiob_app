import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custompopup/custom_popupmenu.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/screen/screen.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/services/service_container.dart';
import 'package:smart_home/utils/icon_data_wrapper.dart';

class ScreenRepository {
  final FileManager fileManager;
  CustomWidgetRepository? customWidgetManager;
  final LoggingService loggingService;

  List<Screen> screens;
  final String key = "screens";
  StreamController screenStreamController = StreamController.broadcast();
  bool loaded = false;

  ScreenRepository({
    required this.fileManager,
    required this.screens,
    this.customWidgetManager,
    required this.loggingService,
  });

  Future<List<Screen>> loadScreens() async {
    //await fileManager.writeJSONList(key, screens);
    if (loaded) {
      screenStreamController.add(screens);
      loaded = true;
      return screens;
    }

    await customWidgetManager?.loadTemplates();

    List<dynamic>? l = await fileManager.getList(key);
    screens = _parseScreens(l);
    loaded = true;
    if (screens.isEmpty) {
      screens.add(
        Screen(
          id: ServiceContainer.randomString(15),
          name: "Template",
          iconWrapper: const IconWrapper(
            iconData: Icons.abc,
            iconDataType: IconDataType.flutterIcons,
          ),
          index: 1,
          widgetTemplates: [],
          enabled: true,
        ),
      );
    }
    screenStreamController.add(screens);

    return screens;
  }

  List<Screen> _parseScreens(List<dynamic>? rawList) {
    final parsed = <Screen>[];
    if (rawList == null) {
      return parsed;
    }
    for (dynamic rawScreens in rawList) {
      Map<String, dynamic> rawMap = rawScreens;
      try {
        Screen s = Screen.fromJSON(
          rawMap,
          customWidgetManager: customWidgetManager!,
        );
        loggingService.debug("ScreenManager | loadScreen | ${s.id}");
        parsed.add(s);
      } catch (e, stackTrace) {
        loggingService.error(
          "ScreenManager | loadScreen | error while Screen.fromJSON",
          e,
        );
        developer.log("Screen.fromJSON stacktrace:", stackTrace: stackTrace);
      }
    }
    return parsed;
  }

  void reload() async {
    screens.clear();
    await customWidgetManager?.reload();

    List<dynamic>? l = await fileManager.getList(key);
    screens = _parseScreens(l);
    loaded = true;
    if (screens.isEmpty) {
      screens.add(
        Screen(
          id: "testID11&",
          name: "Template",
          iconWrapper: const IconWrapper(
            iconData: Icons.abc,
            iconDataType: IconDataType.flutterIcons,
          ),
          index: 1,
          widgetTemplates: [],
          enabled: true,
        ),
      );
    }
    screenStreamController.add(screens);
  }

  void addScreen(Screen screen) async {
    screens.add(screen);
    screenStreamController.add(screens);
    bool suc = await fileManager.writeJSONList(key, screens);
    if (!suc) {
      screens.remove(screen);
      screenStreamController.add(screens);
    }
  }

  void removeScreen(Screen screen) async {
    screens.remove(screen);
    if (screens.isEmpty) {
      screens.add(
        Screen(
          id: "testID11&",
          name: "Template",
          iconWrapper: const IconWrapper(
            iconData: Icons.abc,
            iconDataType: IconDataType.flutterIcons,
          ),
          index: 1,
          widgetTemplates: [],
          enabled: true,
        ),
      );
    }
    screenStreamController.add(screens);
    bool suc = await fileManager.writeJSONList(key, screens);
    if (!suc) {
      screens.add(screen);
      screenStreamController.add(screens);
    }
  }

  void reorderScreen({required int oldIndex, required int newIndex}) async {
    Screen tmp = screens[oldIndex];
    screens.removeAt(oldIndex);
    screens.add(tmp);
    screens.insert(newIndex, tmp);
    screens.removeLast();
    screenStreamController.add(screens);
    bool suc = await fileManager.writeJSONList(key, screens);
    if (!suc) {
      screens.removeAt(newIndex);
      screens.insert(oldIndex, tmp);
      screenStreamController.add(screens);
    }
  }

  void editScreen({
    required Screen screen,
    required String name,
    required IconWrapper iconWrapper,
    required int index,
    required bool enabled,
  }) async {
    int z = -1;
    for (int i = 0; i < screens.length; i++) {
      if (screens[i] == screen) {
        z = i;
        screens[i] = Screen(
          id: screen.id,
          name: name,
          iconWrapper: iconWrapper,
          index: index,
          widgetTemplates: screen.widgetTemplates,
          enabled: enabled,
        );
        break;
      }
    }
    screenStreamController.add(screens);
    bool suc = await fileManager.writeJSONList(key, screens);
    if (!suc) {
      screens[z] = screen;
      screenStreamController.add(screens);
    }
  }

  void update() async {
    bool suc = await fileManager.writeJSONList(key, screens);
    if (suc) {
      screenStreamController.add(screens);
    }
  }

  void templateRemoved(CustomWidget template) async {
    for (Screen s in screens) {
      s.widgetTemplates.removeWhere((element) => template == element);
      for (dynamic temp in s.widgetTemplates) {
        if (temp is CustomGroupWidget) {
          temp.templates.removeWhere((element) => element == template);
        }
      }
    }
    await fileManager.writeJSONList(key, screens);
    screenStreamController.add(screens);
  }

  void templateEdited(CustomWidget template) {
    screenStreamController.add(screens);
  }

  List<String> getDependentDataPoints() {
    final List<String> dataPoints = [];
    final Set<String> visitedWidgetIds = {};
    final Set<CustomPopupmenu> visitedPopupmenus =
        Set<CustomPopupmenu>.identity();
    final Set<CustomGroupWidget> visitedGroups =
        Set<CustomGroupWidget>.identity();

    for (final Screen s in screens) {
      for (final CustomWidget c
          in s.widgetTemplates.whereType<CustomWidget>()) {
        _collectWidgetDependentDataPoints(
          c,
          dataPoints,
          visitedWidgetIds: visitedWidgetIds,
          visitedPopupmenus: visitedPopupmenus,
          visitedGroups: visitedGroups,
        );
      }
    }
    return dataPoints;
  }

  void getDependentDataPointsOfGroup(
    CustomGroupWidget group,
    List<String> dataPoints, {
    Set<String>? visitedWidgetIds,
    Set<CustomPopupmenu>? visitedPopupmenus,
    Set<CustomGroupWidget>? visitedGroups,
  }) {
    final visitedIds = visitedWidgetIds ?? <String>{};
    final visitedPopups = visitedPopupmenus ?? Set<CustomPopupmenu>.identity();
    final visitedGroupSet = visitedGroups ?? Set<CustomGroupWidget>.identity();

    if (!visitedGroupSet.add(group)) {
      return;
    }

    for (final CustomWidget c in group.templates.whereType<CustomWidget>()) {
      _collectWidgetDependentDataPoints(
        c,
        dataPoints,
        visitedWidgetIds: visitedIds,
        visitedPopupmenus: visitedPopups,
        visitedGroups: visitedGroupSet,
      );
    }
  }

  void _collectWidgetDependentDataPoints(
    CustomWidget widget,
    List<String> dataPoints, {
    required Set<String> visitedWidgetIds,
    required Set<CustomPopupmenu> visitedPopupmenus,
    required Set<CustomGroupWidget> visitedGroups,
  }) {
    if (widget is CustomGroupWidget) {
      getDependentDataPointsOfGroup(
        widget,
        dataPoints,
        visitedWidgetIds: visitedWidgetIds,
        visitedPopupmenus: visitedPopupmenus,
        visitedGroups: visitedGroups,
      );
      return;
    }

    if (!visitedWidgetIds.add(widget.id)) {
      return;
    }

    dataPoints.addAll(widget.dependentDataPoints);

    if (widget.customPopupmenu != null) {
      dataPoints.addAll(
        widget.customPopupmenu!.getDependentDataPoints(
          repository: customWidgetManager,
          visitedWidgetIds: visitedWidgetIds,
          visitedPopupmenus: visitedPopupmenus,
          visitedGroups: visitedGroups,
        ),
      );
    }
  }
}
