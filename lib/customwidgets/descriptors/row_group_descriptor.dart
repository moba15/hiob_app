part of 'property_descriptor.dart';

/// Groups multiple [PropertyDescriptor]s side-by-side in a horizontal [Row].
///
/// This is a layout-only container—it does not bind to a widget field itself.
/// Instead, each descriptor in [children] is rendered in an [Expanded] slot on
/// the same line (for example `Min`, `Max`, and `Step` on a slider, or
/// `Prefix` and `Suffix` on a value widget), and [validate] checks all
/// [children] in order.
final class RowGroupDescriptor<W extends CustomWidget>
    extends PropertyDescriptor<W> {
  final List<PropertyDescriptor<W>> children;

  const RowGroupDescriptor({
    required super.key,
    required this.children,
    super.visibleWhen,
  }) : super(label: '');

  @override
  String? validate(W widget) {
    for (final child in children) {
      final error = child.validate(widget);
      if (error != null) return error;
    }
    return null;
  }
}
