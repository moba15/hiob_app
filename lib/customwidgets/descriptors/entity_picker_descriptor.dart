part of 'property_descriptor.dart';

/// Describes a backend-agnostic device state or entity reference.
///
/// Rendered as a `StateSearchBar` that lets the user pick a datapoint ID
/// (for example an ioBroker state ID or a Home Assistant `entity_id`).
final class EntityPickerDescriptor<W extends CustomWidget>
    extends PropertyDescriptor<W> {
  final String? Function(W widget) getter;
  final void Function(W widget, String? value) setter;

  const EntityPickerDescriptor({
    required super.key,
    required super.label,
    super.helpText,
    super.required,
    super.visibleWhen,
    required this.getter,
    required this.setter,
  });

  @override
  String? validate(W widget) {
    if (super.required && (getter(widget)?.isEmpty ?? true)) {
      return '$label is required';
    }
    return null;
  }
}
