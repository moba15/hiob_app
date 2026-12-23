part of 'property_descriptor.dart';

/// Describes an ordered key-value mapping rendered with
/// `MapOrderSettingTemplate`.
///
/// Allows users to add, edit, delete, and reorder string pairs, such as value
/// mappers, multiselection choices, table columns, or RFW datapoint bindings.
final class KeyValueMapDescriptor<W extends CustomWidget>
    extends PropertyDescriptor<W> {
  final Map<String, String> Function(W widget) getter;
  final void Function(W widget, Map<String, String> value) setter;
  final String dialogTitle;
  final String keyInputLabel;
  final String valueInputLabel;
  final String keyTilePrefix;
  final String valueTilePrefix;

  const KeyValueMapDescriptor({
    required super.key,
    required super.label,
    super.helpText,
    super.required,
    super.visibleWhen,
    required this.getter,
    required this.setter,
    required this.dialogTitle,
    required this.keyInputLabel,
    required this.valueInputLabel,
    this.keyTilePrefix = 'Key: ',
    this.valueTilePrefix = 'Value: ',
  });

  @override
  String? validate(W widget) {
    if (super.required && getter(widget).isEmpty) {
      return 'Add at least one entry to $label';
    }
    return null;
  }
}
