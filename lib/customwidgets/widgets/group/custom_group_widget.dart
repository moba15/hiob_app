import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/customwidgets/widgets/group/view/custom_group_widget_view.dart';
import 'package:smart_home/customwidgets/widgets/group/view/settings/custom_group_widget_settings.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/services/service_container.dart';
import 'package:smart_home/utils/icon_data_wrapper.dart';

enum GroupWidgetMasterSwitchType { none, switchAll, switchAny }

class CustomGroupWidget extends CustomWidget {
  List<dynamic> templates;
  bool isExtended;
  IconWrapper? iconWrapper;
  GroupWidgetMasterSwitchType masterSwitchType;
  CustomGroupWidget({
    String? id,
    required super.name,
    this.templates = const [],
    this.isExtended = true,
    this.iconWrapper,
    this.masterSwitchType = GroupWidgetMasterSwitchType.switchAny,
  }) : super(
         type: WidgetType.group,
         id: id ?? ServiceContainer.randomString(12),
         isAbleToPopupMenu: false,
         hasCustomTheme: false,
         customPopupmenu: null,
         customTheme: null,
       );

  CustomWidgetSettingWidget get settingWidget =>
      CustomGroupWidgetSettings(customGroupWidget: this);

  @override
  Widget get widget => CustomGroupWidgetView(customGroupWidget: this);

  @override
  List<String> get dependentDataPoints {
    List<String> dps = [];
    for (dynamic t in templates) {
      if (t is CustomWidget) {
        dps.addAll(t.dependentDataPoints);
      } else {
        throw InvalidDataException("This should never happen!");
      }
    }
    return dps;
  }

  @override
  Map<String, dynamic> toJson() {
    Map<String, dynamic> map = {
      "id": id,
      "name": name,
      "isExtended": isExtended,
      "iconWrapper": iconWrapper,
      "masterSwitchType": masterSwitchType.name,
    };
    List<Map<String, dynamic>> widgets = [];
    for (dynamic w in templates) {
      if (w is CustomGroupWidget) {
        widgets.add(w.toJson());
      } else if (w is CustomDivisionlineWidget) {
        widgets.add(w.toJson());
      } else if (w is CustomWidget) {
        widgets.add(w.toJson());
      } else {
        throw InvalidDataException("Should never happen");
      }
    }
    map["templates"] = widgets;
    return map;
  }

  void addTemplate(CustomWidget template) {
    templates.add(template);
  }

  void addGroup(CustomGroupWidget customGroupWidget) {
    if (!templates.contains(customGroupWidget)) {
      templates.add(customGroupWidget);
    }
  }

  void addLine(CustomDivisionlineWidget line) {
    templates.add(line);
  }

  factory CustomGroupWidget.fromJSON(
    Map<String, dynamic> json,
    List<CustomWidget> allTemplates,
  ) {
    List<dynamic> templates = [];
    if (json["templates"] != null) {
      for (Map<String, dynamic> templatesRaw
          in json["templates"] is String
              ? jsonDecode(json["templates"])
              : json["templates"]) {
        if (templatesRaw.containsKey("widget") ||
            (templatesRaw.containsKey("type") &&
                templatesRaw["type"] != "divisionLine" &&
                templatesRaw["type"] != "group")) {
          final match = allTemplates
              .where((element) => element.id == templatesRaw["id"])
              .firstOrNull;
          if (match == null) {
            continue; //TODO: Delete From file
          }
          templates.add(match);
        } else if (templatesRaw.containsKey("isExtended")) {
          templates.add(CustomGroupWidget.fromJSON(templatesRaw, allTemplates));
        } else if (templatesRaw.containsKey("type") &&
            templatesRaw["type"] == "divisionLine") {
          templates.add(CustomDivisionlineWidget.fromJson(templatesRaw));
        }
      }
    }
    //!Support for older versions
    IconWrapper iconWrapper = const IconWrapper();
    if (json["iconID"] != null) {
      iconWrapper = IconWrapper(
        iconDataType: IconDataType.flutterIcons,
        iconData: IconData(
          int.parse(json["iconID"], radix: 16),
          fontFamily: "MaterialIcons",
        ),
      );
    } else if (json["iconWrapper"] != null) {
      iconWrapper = IconWrapper.fromJSON(json["iconWrapper"]);
    }
    return CustomGroupWidget(
      id: json["id"] ?? ServiceContainer.randomString(12),
      name: json["name"],
      templates: templates,
      isExtended: json["isExtended"] ?? true,
      iconWrapper: iconWrapper,
      masterSwitchType: json["masterSwitchType"] != null
          ? GroupWidgetMasterSwitchType.values.firstWhere(
              (element) => element.name == json["masterSwitchType"],
              orElse: () => GroupWidgetMasterSwitchType.switchAny,
            )
          : GroupWidgetMasterSwitchType.switchAny,
    );
  }

  @override
  CustomGroupWidget clone() {
    return CustomGroupWidget(
      id: ServiceContainer.randomString(12),
      name: name,
      templates: List.from(templates),
      isExtended: isExtended,
      iconWrapper: iconWrapper,
      masterSwitchType: masterSwitchType,
    );
  }

  void addTemplates(List<CustomWidget> templates) {
    for (CustomWidget t in templates) {
      if (!this.templates.contains(t)) {
        this.templates.add(t);
      }
    }
  }

  void removeTemplate(dynamic template) {
    templates.remove(template);
  }

  void reorder({required int oldIndex, required int newIndex}) {
    dynamic tmp = templates[oldIndex];
    if (newIndex >= templates.length) {
      templates.add(tmp);
    }
    templates.removeAt(oldIndex);
    templates.insert(newIndex, tmp);
    if (newIndex >= templates.length - 1) {
      templates.removeLast();
    }
  }

  void removeTemplateAtIndex(int index) {
    templates.removeAt(index);
  }

  bool getMasterSwitchValue(DeviceState state) {
    final switchValues = templates
        .whereType<CustomSwitchWidget>()
        .where((widget) => widget.dataPoint != null)
        .map(
          (widget) =>
              widget.sendIfOn == state.getValue(widget.dataPoint).toString(),
        );

    return switch (masterSwitchType) {
      GroupWidgetMasterSwitchType.none => false,
      GroupWidgetMasterSwitchType.switchAny => switchValues.any((v) => v),
      GroupWidgetMasterSwitchType.switchAll => switchValues.every((v) => v),
    };
  }

  void setMasterSwitchValue(DeviceStateBloc bloc, bool value) {
    if (masterSwitchType == GroupWidgetMasterSwitchType.none) {
      return;
    }

    for (final widget in templates.whereType<CustomSwitchWidget>()) {
      final dataPoint = widget.dataPoint;
      if (dataPoint == null) continue;

      final rawValue = value ? widget.sendIfOn : widget.sendIfOff;
      bloc.add(
        DeviceControlRequested(
          deviceId: dataPoint,
          value: bool.tryParse(rawValue.trim()) ?? rawValue,
        ),
      );
    }
  }
}
