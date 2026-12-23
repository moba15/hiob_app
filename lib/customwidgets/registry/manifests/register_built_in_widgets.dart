import 'package:smart_home/customwidgets/registry/manifests/button_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/colorpicker_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/divisionline_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/input_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/multiselection_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/networkplayer_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/slider_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/switch_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/table_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/value_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/manifests/webview_widget_manifest.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';

/// Registers all 11 built-in widget manifests in [WidgetRegistry].
void registerBuiltInWidgets() {
  WidgetRegistry.register(SwitchWidgetManifest());
  WidgetRegistry.register(SliderWidgetManifest());
  WidgetRegistry.register(ButtonWidgetManifest());
  WidgetRegistry.register(ValueWidgetManifest());
  WidgetRegistry.register(InputWidgetManifest());
  WidgetRegistry.register(TableWidgetManifest());
  WidgetRegistry.register(WebViewWidgetManifest());
  WidgetRegistry.register(ColorPickerWidgetManifest());
  WidgetRegistry.register(MultiselectionWidgetManifest());
  WidgetRegistry.register(NetworkPlayerWidgetManifest());
  WidgetRegistry.register(DivisionLineWidgetManifest());
}
