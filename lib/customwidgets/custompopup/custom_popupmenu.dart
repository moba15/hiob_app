import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:smart_home/customwidgets/custompopup/view/cutsom_popupmenu_view.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/registry/widget_factory.dart';
import 'package:smart_home/services/service_container.dart';
import 'package:smart_home/utils/reorder_helper.dart';

part 'custom_popupmenu.freezed.dart';
part 'custom_popupmenu.g.dart';

@unfreezed
abstract class CustomPopupmenu with _$CustomPopupmenu {
  CustomPopupmenu._();

  factory CustomPopupmenu({
    @CustomWidgetConverter() required List<CustomWidget> customWidgets,
  }) = _CustomPopupmenu;

  factory CustomPopupmenu.fromJson(Map<String, dynamic> json) =>
      _$CustomPopupmenuFromJson(json);

  bool tryOpen(BuildContext context) {
    if (customWidgets.isEmpty) {
      return false;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => CutsomPopupmenuView(customPopupmenu: this),
    );

    return true;
  }

  List<String> getDependentDataPoints() {
    List<String> dataPoints = [];
    for (CustomWidget customWidget in customWidgets) {
      dataPoints.addAll(customWidget.dependentDataPoints);
    }
    return dataPoints;
  }

  void reorder(int oldIndex, int newIndex) {
    ReorderHelper.rorderList(
      customWidgets,
      oldIndex: oldIndex,
      newIndex: newIndex,
    );
  }

  CustomPopupmenu clone() {
    return CustomPopupmenu(
      customWidgets: customWidgets.map((w) => w.clone()).toList(),
    );
  }
}

class CustomWidgetConverter
    implements JsonConverter<CustomWidget, Map<String, dynamic>> {
  const CustomWidgetConverter();
  @override
  CustomWidget fromJson(Map<String, dynamic> json) {
    return WidgetFactory.fromJson(json) ??
        CustomValueWidget(
          id: ServiceContainer.randomString(12),
          name: "Please only use new widgets",
          dataPoint: null,
        );
  }

  @override
  Map<String, dynamic> toJson(CustomWidget object) {
    return object.toJson();
  }
}
