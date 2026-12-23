import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/button/custom_button_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/button/view/custom_button_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class ButtonWidgetManifest extends WidgetManifest<CustomButtonWidget> {
  @override
  String get typeKey => 'button';

  @override
  WidgetType get widgetType => WidgetType.button;

  @override
  String get displayName => 'Button';

  @override
  IconData get icon => Icons.smart_button;

  @override
  List<PropertyDescriptor<CustomButtonWidget>> get properties => [
    StringDescriptor(
      key: 'label',
      label: 'Label (optional)',
      getter: (w) => w.label,
      setter: (w, v) => w.label = v,
      helpText: 'Optional title shown next to the button.',
    ),
    EntityPickerDescriptor(
      key: 'dataPoint',
      label: 'Device State',
      required: true,
      getter: (w) => w.dataPoint,
      setter: (w, v) => w.dataPoint = v,
      helpText: 'The device state triggered when the button is pressed.',
    ),
    StringDescriptor(
      key: 'buttonLabel',
      label: 'Button label (optional)',
      getter: (w) => w.buttonLabel,
      setter: (w, v) => w.buttonLabel = v,
      helpText: 'Text displayed inside the button itself.',
    ),
  ];

  @override
  CustomButtonWidget createDefault() =>
      CustomButtonWidget(id: '', name: '', dataPoint: null);

  @override
  CustomButtonWidget fromJson(Map<String, dynamic> json) =>
      CustomButtonWidget.fromJson(json);

  @override
  Widget buildView(CustomButtonWidget widget, BuildContext context) =>
      CustomButtonWidgetView(customButtonWidget: widget);
}
