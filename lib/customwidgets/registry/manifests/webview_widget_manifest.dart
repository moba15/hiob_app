import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/webview/custom_webview_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/webview/view/custom_webview_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class WebViewWidgetManifest extends WidgetManifest<CustomWebViewWidget> {
  @override
  String get typeKey => 'webViewNew';

  @override
  WidgetType get widgetType => WidgetType.webViewNew;

  @override
  String get displayName => 'Web view';

  @override
  IconData get icon => Icons.web;

  @override
  List<PropertyDescriptor<CustomWebViewWidget>> get properties => [
    EntityPickerDescriptor(
      key: 'dataPoint',
      label: 'Device State (optional)',
      getter: (w) => w.dataPoint,
      setter: (w, v) => w.dataPoint = v,
      helpText: 'Optional state providing a dynamic URL.',
    ),
    StringDescriptor(
      key: 'url',
      label: 'URL (optional)',
      getter: (w) => w.url,
      setter: (w, v) => w.url = v,
      helpText: 'Static URL loaded when no datapoint is assigned.',
    ),
    BooleanDescriptor(
      key: 'image',
      label: 'Load as image',
      subtitle: 'Render the URL directly as an image instead of a WebView',
      getter: (w) => w.image,
      setter: (w, v) => w.image = v,
      helpText: 'Enable to fix image loading issues for direct image URLs.',
    ),
    BooleanDescriptor(
      key: 'enabledZoom',
      label: 'Zoom',
      getter: (w) => w.enabledZoom,
      setter: (w, v) => w.enabledZoom = v,
      helpText: 'Allow pinch-to-zoom inside the WebView.',
    ),
    BooleanDescriptor(
      key: 'enableInlineScroll',
      label: 'Inline scrolling',
      getter: (w) => w.enableInlineScroll,
      setter: (w, v) => w.enableInlineScroll = v,
      helpText: 'Allow vertical scrolling within the WebView card.',
    ),
    NumberDescriptor(
      key: 'height',
      label: 'Height (px)',
      min: 100,
      max: 2000,
      useSlider: true,
      getter: (w) => w.height,
      setter: (w, v) => w.height = v.toInt(),
      helpText: 'Height of the embedded WebView in logical pixels.',
    ),
  ];

  @override
  bool validate(CustomWebViewWidget widget) =>
      super.validate(widget) &&
      (widget.dataPoint != null ||
          (widget.url != null && widget.url!.isNotEmpty));

  @override
  CustomWebViewWidget createDefault() =>
      CustomWebViewWidget(id: '', name: '', dataPoint: null);

  @override
  CustomWebViewWidget fromJson(Map<String, dynamic> json) =>
      CustomWebViewWidget.fromJson(json);

  @override
  Widget buildView(CustomWebViewWidget widget, BuildContext context) =>
      CustomWebViewWidgetView(customWebViewWidget: widget);
}
