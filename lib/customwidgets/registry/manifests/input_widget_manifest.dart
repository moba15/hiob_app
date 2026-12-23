import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/input/custom_input_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/input/view/custom_input_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class InputWidgetManifest extends WidgetManifest<CustomInputWidget> {
  @override
  String get typeKey => 'input';

  @override
  WidgetType get widgetType => WidgetType.input;

  @override
  String get displayName => 'Input';

  @override
  IconData get icon => Icons.input;

  @override
  List<PropertyDescriptor<CustomInputWidget>> get properties => [
    StringDescriptor(
      key: 'label',
      label: 'Label (optional)',
      getter: (w) => w.label,
      setter: (w, v) => w.label = v,
      helpText: 'Optional label displayed alongside the input field.',
    ),
    EntityPickerDescriptor(
      key: 'dataPoint',
      label: 'Device State',
      required: true,
      getter: (w) => w.dataPoint,
      setter: (w, v) => w.dataPoint = v,
      helpText: 'State updated when text is submitted.',
    ),
    RowGroupDescriptor(
      key: 'hints',
      children: [
        StringDescriptor(
          key: 'hintText',
          label: 'Hint text (optional)',
          getter: (w) => w.hintText,
          setter: (w, v) => w.hintText = v,
          helpText: 'Placeholder shown when the input field is empty.',
        ),
        StringDescriptor(
          key: 'suffix',
          label: 'Suffix (optional)',
          getter: (w) => w.suffix,
          setter: (w, v) => w.suffix = v,
          helpText: 'Unit or suffix displayed inside the input field.',
        ),
      ],
    ),
    EnumDescriptor<CustomInputWidget, CustomInputSendMethod>(
      key: 'customInputSendMethod',
      label: 'Input send method',
      values: CustomInputSendMethod.values,
      itemLabel: (e) => e.name,
      getter: (w) => w.customInputSendMethod,
      setter: (w, v) => w.customInputSendMethod = v,
      helpText: 'Controls when entered text is sent to the backend.',
    ),
    EnumDescriptor<CustomInputWidget, CustomInputDisplayConentType>(
      key: 'customInputDisplayConentType',
      label: 'Input display method',
      values: CustomInputDisplayConentType.values,
      itemLabel: (e) => e.name,
      getter: (w) => w.customInputDisplayConentType,
      setter: (w, v) => w.customInputDisplayConentType = v,
      helpText: 'How the current state value is displayed in the input field.',
    ),
    BooleanDescriptor(
      key: 'fullSize',
      label: 'Fullsize',
      getter: (w) => w.fullSize,
      setter: (w, v) => w.fullSize = v,
      helpText: 'Expand the input field across the full width of the card.',
    ),
  ];

  @override
  CustomInputWidget createDefault() => CustomInputWidget(
    id: '',
    name: '',
    hintText: '',
    dataPoint: null,
    suffix: '',
  );

  @override
  CustomInputWidget fromJson(Map<String, dynamic> json) =>
      CustomInputWidget.fromJson(json);

  @override
  Widget buildView(CustomInputWidget widget, BuildContext context) =>
      CustomInputWidgetView(customInputWidget: widget);
}
