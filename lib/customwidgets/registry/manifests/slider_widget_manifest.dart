import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/slider/custom_slider_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/slider/view/custom_slider_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class SliderWidgetManifest extends WidgetManifest<CustomSliderWidget> {
  @override
  String get typeKey => 'slider';

  @override
  WidgetType get widgetType => WidgetType.slider;

  @override
  String get displayName => 'Slider';

  @override
  IconData get icon => Icons.tune;

  @override
  List<PropertyDescriptor<CustomSliderWidget>> get properties => [
    StringDescriptor(
      key: 'label',
      label: 'Label (optional)',
      emptyAsNull: true,
      getter: (w) => w.label,
      setter: (w, v) => w.label = v,
      helpText: 'Optional title displayed above the slider.',
    ),
    EntityPickerDescriptor(
      key: 'dataPoint',
      label: 'Device State',
      required: true,
      getter: (w) => w.dataPoint,
      setter: (w, v) => w.dataPoint = v,
      helpText: 'Numeric state controlled by this slider.',
    ),
    RowGroupDescriptor(
      key: 'range',
      children: [
        NumberDescriptor(
          key: 'min',
          label: 'Min',
          allowNegative: true,
          getter: (w) => w.min,
          setter: (w, v) => w.min = v.toInt(),
          helpText: 'Minimum value (negative values allowed).',
        ),
        NumberDescriptor(
          key: 'max',
          label: 'Max',
          allowNegative: true,
          getter: (w) => w.max,
          setter: (w, v) => w.max = v.toInt(),
          helpText: 'Maximum value (must be greater than Min).',
        ),
        NumberDescriptor(
          key: 'step',
          label: 'Step',
          min: 1,
          getter: (w) => w.step,
          setter: (w, v) => w.step = v.toInt(),
          helpText: 'Step increment for slider divisions.',
        ),
      ],
    ),
    EnumDescriptor<CustomSliderWidget, CustomSliderWidgetUpdateStrategy>(
      key: 'customSliderWidgetUpdateStrategy',
      label: 'Update strategy',
      values: CustomSliderWidgetUpdateStrategy.values,
      itemLabel: (e) => switch (e) {
        CustomSliderWidgetUpdateStrategy.onChange => 'On Change',
        CustomSliderWidgetUpdateStrategy.onFinish => 'On Finish',
      },
      getter: (w) => w.customSliderWidgetUpdateStrategy,
      setter: (w, v) => w.customSliderWidgetUpdateStrategy =
          v ?? CustomSliderWidgetUpdateStrategy.onFinish,
      helpText: 'Send updates continuously while dragging or only on release.',
    ),
  ];

  @override
  bool validate(CustomSliderWidget widget) =>
      super.validate(widget) && widget.min < widget.max;

  @override
  CustomSliderWidget createDefault() =>
      CustomSliderWidget(id: '', name: '', dataPoint: null);

  @override
  CustomSliderWidget fromJson(Map<String, dynamic> json) =>
      CustomSliderWidget.fromJson(json);

  @override
  Widget buildView(CustomSliderWidget widget, BuildContext context) =>
      CustomSliderWidgetView(customSliderWidget: widget);
}
