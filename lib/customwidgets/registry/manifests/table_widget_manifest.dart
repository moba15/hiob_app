import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/table/custom_table_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/table/view/custom_table_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class TableWidgetManifest extends WidgetManifest<CustomTableWidget> {
  @override
  String get typeKey => 'tableNew';

  @override
  WidgetType get widgetType => WidgetType.tableNew;

  @override
  String get displayName => 'Table';

  @override
  IconData get icon => Icons.table_chart;

  @override
  List<PropertyDescriptor<CustomTableWidget>> get properties => [
    EntityPickerDescriptor(
      key: 'dataPoint',
      label: 'Device State',
      required: true,
      getter: (w) => w.dataPoint,
      setter: (w, v) => w.dataPoint = v,
      helpText: 'State containing the JSON array rendered as table rows.',
    ),
    StringDescriptor(
      key: 'header',
      label: 'Header (optional)',
      getter: (w) => w.header,
      setter: (w, v) => w.header = v,
      helpText: 'Optional heading displayed above the table.',
    ),
    KeyValueMapDescriptor(
      key: 'columns',
      label: 'Columns',
      required: true,
      getter: (w) => w.columns,
      setter: (w, v) => w.columns = v,
      dialogTitle: 'Column',
      keyInputLabel: 'Column key from json',
      valueInputLabel: 'Column name',
      keyTilePrefix: 'Column json: ',
      valueTilePrefix: 'Column name: ',
      helpText: 'Map JSON property keys to visible table column headers.',
    ),
    NumberDescriptor(
      key: 'elementsPerPage',
      label: 'Rows per page',
      min: 1,
      getter: (w) => w.elementsPerPage,
      setter: (w, v) => w.elementsPerPage = v.toInt(),
      helpText: 'Maximum number of rows shown per page.',
    ),
    BooleanDescriptor(
      key: 'initialSortEnabled',
      label: 'Initial sort',
      getter: (w) => w.initialSortEnabled,
      setter: (w, v) => w.initialSortEnabled = v,
      helpText: 'Sort the table automatically when it loads.',
    ),
    NumberDescriptor(
      key: 'initalSortColumn',
      label: 'Initial sort column (optional)',
      min: 0,
      visibleWhen: (w) => w.initialSortEnabled,
      getter: (w) => w.initalSortColumn,
      setter: (w, v) => w.initalSortColumn = v.toInt(),
      helpText: 'Zero-based column index to sort by initially.',
    ),
    BooleanDescriptor(
      key: 'sortAsc',
      label: 'Sort ascending',
      visibleWhen: (w) => w.initialSortEnabled,
      getter: (w) => w.sortAsc,
      setter: (w, v) => w.sortAsc = v,
      helpText:
          'Sort in ascending order when enabled, or descending otherwise.',
    ),
  ];

  @override
  CustomTableWidget createDefault() =>
      CustomTableWidget(id: '', name: '', dataPoint: null, columns: {});

  @override
  CustomTableWidget fromJson(Map<String, dynamic> json) =>
      CustomTableWidget.fromJson(json);

  @override
  Widget buildView(CustomTableWidget widget, BuildContext context) =>
      CustomTableWidgetView(customTableWidget: widget);
}
