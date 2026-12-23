import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/view/custom_switch_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class SwitchWidgetManifest extends WidgetManifest<CustomSwitchWidget> {
  @override
  String get typeKey => 'switchWidget';

  @override
  WidgetType get widgetType => WidgetType.switchWidget;

  @override
  String get displayName => 'Switch';

  @override
  IconData get icon => Icons.toggle_on;

  @override
  List<PropertyDescriptor<CustomSwitchWidget>> get properties => [
    EntityPickerDescriptor(
      key: 'dataPoint',
      label: 'Device State',
      required: true,
      getter: (w) => w.dataPoint,
      setter: (w, v) => w.dataPoint = v,
      helpText: 'The device state toggled by this switch.',
    ),
    StringDescriptor(
      key: 'label',
      label: 'Label (optional)',
      getter: (w) => w.label,
      setter: (w, v) => w.label = v,
      helpText: 'Optional title shown instead of the template name.',
    ),
    StringDescriptor(
      key: 'sendIfOn',
      label: 'Send if on',
      getter: (w) => w.sendIfOn,
      setter: (w, v) => w.sendIfOn = v ?? 'true',
      helpText: 'Value sent to the backend when turning the switch on.',
    ),
    StringDescriptor(
      key: 'sendIfOff',
      label: 'Send if off',
      getter: (w) => w.sendIfOff,
      setter: (w, v) => w.sendIfOff = v ?? 'false',
      helpText: 'Value sent to the backend when turning the switch off.',
    ),
  ];

  @override
  CustomSwitchWidget createDefault() =>
      CustomSwitchWidget(id: '', name: '', dataPoint: null);

  @override
  CustomSwitchWidget fromJson(Map<String, dynamic> json) =>
      CustomSwitchWidget.fromJson(json);

  @override
  Widget buildView(CustomSwitchWidget widget, BuildContext context) =>
      CustomSwitchWidgetView(customSwitchWidget: widget);
}
