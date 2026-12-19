import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/multiselection/custom_multiselection_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/multiselection/view/custom_multiselection_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class MultiselectionWidgetManifest
    extends WidgetManifest<CustomMultiselectionWidget> {
  @override
  String get typeKey => 'multiselection';

  @override
  WidgetType get widgetType => WidgetType.multiselection;

  @override
  String get displayName => 'Multiselection';

  @override
  IconData get icon => Icons.list_alt;

  @override
  List<PropertyDescriptor<CustomMultiselectionWidget>> get properties => [
    EntityPickerDescriptor(
      key: 'dataPoint',
      label: 'Device State',
      required: true,
      getter: (w) => w.dataPoint,
      setter: (w, v) => w.dataPoint = v,
      helpText: 'State whose value is selected from the predefined options.',
    ),
    StringDescriptor(
      key: 'label',
      label: 'Label (optional)',
      getter: (w) => w.label,
      setter: (w, v) => w.label = v,
      helpText: 'Optional title shown instead of the template name.',
    ),
    EnumDescriptor<CustomMultiselectionWidget, DropdownMenuMode>(
      key: 'dropdownMenuMode',
      label: 'Menu display mode',
      values: DropdownMenuMode.values,
      itemLabel: (mode) => switch (mode) {
        DropdownMenuMode.dropdown => 'Dropdown',
        DropdownMenuMode.dialog => 'Dialog',
        DropdownMenuMode.bottomSheet => 'Bottom sheet',
      },
      getter: (w) => w.dropdownMenuMode,
      setter: (w, v) => w.dropdownMenuMode = v ?? DropdownMenuMode.dropdown,
      helpText: 'How the selection menu opens when tapped.',
    ),
    KeyValueMapDescriptor(
      key: 'selections',
      label: 'Selections',
      required: true,
      getter: (w) => w.selections,
      setter: (w, v) => w.selections = v,
      dialogTitle: 'Selection',
      keyInputLabel: 'Value',
      valueInputLabel: 'Display name',
      keyTilePrefix: 'Value: ',
      valueTilePrefix: 'Name: ',
      helpText: 'Add and reorder selectable state values and display labels.',
    ),
  ];

  @override
  CustomMultiselectionWidget createDefault() => CustomMultiselectionWidget(
    id: '',
    name: '',
    dataPoint: null,
    selections: {},
  );

  @override
  CustomMultiselectionWidget fromJson(Map<String, dynamic> json) =>
      CustomMultiselectionWidget.fromJson(json);

  @override
  Widget buildView(CustomMultiselectionWidget widget, BuildContext context) =>
      CustomMultiselectionWidgetView(customMultiselectionWidget: widget);
}
