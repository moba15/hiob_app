part of 'property_descriptor.dart';

/// Describes a text input property rendered as a `TextField`.
///
/// Use [emptyAsNull] when an empty string should clear the underlying field to
/// `null` (for example optional labels), and increase [maxLines] for multi-line
/// inputs such as `.rfwtxt` templates.
final class StringDescriptor<W extends CustomWidget>
    extends PropertyDescriptor<W> {
  final String? Function(W widget) getter;
  final void Function(W widget, String? value) setter;
  final String? hintText;
  final bool emptyAsNull;
  final int maxLines;

  const StringDescriptor({
    required super.key,
    required super.label,
    super.helpText,
    super.required,
    super.visibleWhen,
    required this.getter,
    required this.setter,
    this.hintText,
    this.emptyAsNull = false,
    this.maxLines = 1,
  });

  @override
  String? validate(W widget) {
    if (super.required && (getter(widget)?.trim().isEmpty ?? true)) {
      return '$label is required';
    }
    return null;
  }
}
