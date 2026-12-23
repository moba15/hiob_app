import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/view/custom_divisionline_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class DivisionLineWidgetManifest
    extends WidgetManifest<CustomDivisionlineWidget> {
  @override
  String get typeKey => 'divisionLine';

  @override
  WidgetType get widgetType => WidgetType.divisionLine;

  @override
  String get displayName => 'Line';

  @override
  IconData get icon => Icons.horizontal_rule;

  @override
  List<PropertyDescriptor<CustomDivisionlineWidget>> get properties => [
    NumberDescriptor(
      key: 'thickness',
      label: 'Thickness',
      min: 1,
      required: true,
      getter: (w) => (w.thickness as num?) ?? 1,
      setter: (w, v) => w.thickness = v.toInt(),
      helpText: 'Line thickness in logical pixels (must be at least 1).',
    ),
  ];

  @override
  bool validate(CustomDivisionlineWidget widget) =>
      super.validate(widget) && ((widget.thickness as num?) ?? 0) > 0;

  @override
  CustomDivisionlineWidget createDefault() =>
      CustomDivisionlineWidget(id: '', name: '');

  @override
  CustomDivisionlineWidget fromJson(Map<String, dynamic> json) =>
      CustomDivisionlineWidget.fromJson(json);

  @override
  Widget buildView(CustomDivisionlineWidget widget, BuildContext context) =>
      CustomDivisionlineWidgetView(customDivisionlineWidget: widget);
}
