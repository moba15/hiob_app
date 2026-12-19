part of 'property_descriptor.dart';

/// Describes a boolean toggle property rendered as a `SwitchListTile`.
///
/// Used for on/off widget options such as zoom, inline scrolling, or image
/// mode.
final class BooleanDescriptor<W extends CustomWidget>
    extends PropertyDescriptor<W> {
  final bool Function(W widget) getter;
  final void Function(W widget, bool value) setter;
  final String? subtitle;

  const BooleanDescriptor({
    required super.key,
    required super.label,
    super.helpText,
    super.visibleWhen,
    required this.getter,
    required this.setter,
    this.subtitle,
  });
}
