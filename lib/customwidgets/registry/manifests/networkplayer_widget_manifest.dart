import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/networkplayer/custom_networkplayer_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/networkplayer/view/custom_networkplayer_widget_view.dart';
import 'package:smart_home/customwidgets/descriptors/property_descriptor.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

class NetworkPlayerWidgetManifest
    extends WidgetManifest<CustomNetworkPlayerWidget> {
  @override
  String get typeKey => 'networkPlayer';

  @override
  WidgetType get widgetType => WidgetType.networkPlayer;

  @override
  String get displayName => 'Network player';

  @override
  IconData get icon => Icons.videocam;

  @override
  List<PropertyDescriptor<CustomNetworkPlayerWidget>> get properties => [
    StringDescriptor(
      key: 'url',
      label: 'Stream URL',
      required: true,
      getter: (w) => w.url,
      setter: (w, v) => w.url = v,
      helpText: 'RTSP or HTTP video stream URL for the network player.',
    ),
    RowGroupDescriptor(
      key: 'aspectRatio',
      children: [
        NumberDescriptor(
          key: 'width',
          label: 'Aspect width',
          min: 5,
          max: 20,
          useSlider: true,
          getter: (w) => w.width,
          setter: (w, v) => w.width = v.toInt(),
          helpText: 'Horizontal aspect ratio component (e.g. 16 for 16:9).',
        ),
        NumberDescriptor(
          key: 'height',
          label: 'Aspect height',
          min: 5,
          max: 20,
          useSlider: true,
          getter: (w) => w.height,
          setter: (w, v) => w.height = v.toInt(),
          helpText: 'Vertical aspect ratio component (e.g. 9 for 16:9).',
        ),
      ],
    ),
  ];

  @override
  CustomNetworkPlayerWidget createDefault() =>
      CustomNetworkPlayerWidget(id: '', name: '');

  @override
  CustomNetworkPlayerWidget fromJson(Map<String, dynamic> json) =>
      CustomNetworkPlayerWidget.fromJson(json);

  @override
  Widget buildView(CustomNetworkPlayerWidget widget, BuildContext context) =>
      CustomNetworkPlayerWidgetView(customNetworkPlayer: widget);
}
