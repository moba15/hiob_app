import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/colorpicker/custom_colorpicker_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/colorpicker/view/custom_colorpicker_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class ColorPickerWidgetManifest
    extends WidgetManifest<CustomColorPickerWidget> {
  @override
  String get typeKey => 'colorPicker';

  @override
  WidgetType get widgetType => WidgetType.colorPicker;

  @override
  String get displayName => 'Colorpicker';

  @override
  IconData get icon => Icons.color_lens;

  @override
  List<PropertyDescriptor<CustomColorPickerWidget>> get properties => [
    EntityPickerDescriptor(
      key: 'dataPoint',
      label: 'Device State',
      required: true,
      getter: (w) => w.dataPoint,
      setter: (w, v) => w.dataPoint = v,
      helpText: 'Hex color state controlled by the color picker.',
    ),
    StringDescriptor(
      key: 'label',
      label: 'Label (optional)',
      getter: (w) => w.label,
      setter: (w, v) => w.label = v,
      helpText: 'Optional title shown instead of the template name.',
    ),
    StringDescriptor(
      key: 'prefix',
      label: 'Hex prefix (optional)',
      getter: (w) => w.prefix,
      setter: (w, v) => w.prefix = v ?? '',
      helpText: 'Prefix prepended to hex values (e.g. # or 0x).',
    ),
    BooleanDescriptor(
      key: 'alpha',
      label: 'Include Alpha Value',
      getter: (w) => (w.alpha as bool?) ?? false,
      setter: (w, v) => w.alpha = v,
      helpText: 'Include the alpha channel in the hex color string.',
    ),
    BooleanDescriptor(
      key: 'shadesSelection',
      label: 'Shades selection',
      getter: (w) => (w.shadesSelection as bool?) ?? true,
      setter: (w, v) => w.shadesSelection = v,
      helpText: 'Allow selecting lighter and darker color shades.',
    ),
    CustomFieldDescriptor(
      key: 'pickersEnabled',
      label: 'Picker Types',
      helpText: 'Choose which color picker tabs are available.',
      builder: (context, widget, notifyChanged) {
        final pickers = Map<ColorPickerType, bool>.from(widget.pickersEnabled);
        for (final type in ColorPickerType.values) {
          if (type != ColorPickerType.custom && !pickers.containsKey(type)) {
            pickers[type] = false;
          }
        }
        if (pickers.length != widget.pickersEnabled.length) {
          widget.pickersEnabled = pickers;
        }
        final entries = pickers.entries.toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gap(12),
            const Text('Types', style: TextStyle(fontSize: 20)),
            for (final entry in entries)
              CheckboxListTile(
                key: ValueKey(entry.key),
                title: Text(_mapTypeToName(entry.key)),
                value: entry.value,
                onChanged: (checked) {
                  final updated = Map<ColorPickerType, bool>.from(
                    widget.pickersEnabled,
                  )..[entry.key] = checked ?? false;
                  widget.pickersEnabled = updated;
                  notifyChanged();
                },
              ),
          ],
        );
      },
    ),
  ];

  static String _mapTypeToName(ColorPickerType type) => switch (type) {
    ColorPickerType.wheel => 'Wheel',
    ColorPickerType.bw => 'Black and White',
    ColorPickerType.accent => 'Accent',
    ColorPickerType.primary => 'Primary',
    ColorPickerType.both => 'Primary & Accent',
    _ => type.name,
  };

  @override
  CustomColorPickerWidget createDefault() =>
      CustomColorPickerWidget(id: '', name: '', dataPoint: null);

  @override
  CustomColorPickerWidget fromJson(Map<String, dynamic> json) =>
      CustomColorPickerWidget.fromJson(json);

  @override
  Widget buildView(CustomColorPickerWidget widget, BuildContext context) =>
      CustomColorPickerWidgetView(customColorPickerWidget: widget);
}
