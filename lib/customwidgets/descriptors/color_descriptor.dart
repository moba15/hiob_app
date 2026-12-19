part of 'property_descriptor.dart';

/// Describes a [Color] property rendered as a color picker tile.
///
/// Allows users to choose or clear an optional accent or highlight color on a
/// widget.
final class ColorDescriptor<W extends CustomWidget>
    extends PropertyDescriptor<W> {
  final Color? Function(W widget) getter;
  final void Function(W widget, Color? value) setter;

  const ColorDescriptor({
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
    if (super.required && getter(widget) == null) {
      return '$label is required';
    }
    return null;
  }
}
