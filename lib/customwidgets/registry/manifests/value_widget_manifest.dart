import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/view/custom_value_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class ValueWidgetManifest extends WidgetManifest<CustomValueWidget> {
  @override
  String get typeKey => 'valueNew';

  @override
  WidgetType get widgetType => WidgetType.valueNew;

  @override
  String get displayName => 'Value';

  @override
  IconData get icon => Icons.sensors;

  @override
  List<PropertyDescriptor<CustomValueWidget>> get properties => [
    EntityPickerDescriptor(
      key: 'dataPoint',
      label: 'Device State',
      required: true,
      getter: (w) => w.dataPoint,
      setter: (w, v) => w.dataPoint = v,
      helpText: 'The state whose value is displayed.',
    ),
    StringDescriptor(
      key: 'label',
      label: 'Label (optional)',
      getter: (w) => w.label,
      setter: (w, v) => w.label = v,
      helpText: 'Optional title shown instead of the template name.',
    ),
    RowGroupDescriptor(
      key: 'affixes',
      children: [
        StringDescriptor(
          key: 'prefix',
          label: 'Prefix (optional)',
          getter: (w) => w.prefix,
          setter: (w, v) => w.prefix = v,
          helpText: 'Text prepended before the formatted value.',
        ),
        StringDescriptor(
          key: 'suffix',
          label: 'Suffix (optional)',
          getter: (w) => w.suffix,
          setter: (w, v) => w.suffix = v,
          helpText: 'Unit or text appended after the value (e.g. °C, %).',
        ),
      ],
    ),
    NumberDescriptor(
      key: 'round',
      label: 'Round',
      min: 0,
      getter: (w) => w.round,
      setter: (w, v) => w.round = v.toInt(),
      helpText: 'Number of decimal places for numeric values.',
    ),
    KeyValueMapDescriptor(
      key: 'valueMapper',
      label: 'Value mapper',
      getter: (w) => w.valueMapper,
      setter: (w, v) => w.valueMapper = v,
      dialogTitle: 'Value Mapper (optional)',
      keyInputLabel: 'Value to map from',
      valueInputLabel: 'Value to map to',
      keyTilePrefix: 'Map from: ',
      valueTilePrefix: 'Map to: ',
      helpText: 'Replace raw state values with human-readable labels.',
    ),
  ];

  @override
  CustomValueWidget createDefault() =>
      CustomValueWidget(id: '', name: '', dataPoint: null);

  @override
  CustomValueWidget fromJson(Map<String, dynamic> json) =>
      CustomValueWidget.fromJson(json);

  @override
  Widget buildView(CustomValueWidget widget, BuildContext context) =>
      CustomValueWidgetView(customValueWidget: widget);
}
