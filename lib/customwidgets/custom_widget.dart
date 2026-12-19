import 'package:flutter/material.dart';
import 'package:smart_home/customwidgets/custom_theme_for_widget/common_impl/label/widget_label_theme.dart';
import 'package:smart_home/customwidgets/custom_theme_for_widget/widget_theme.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';

enum WidgetType {
  group,
  input,
  button,
  webViewNew,
  tableNew,
  valueNew,
  multiselection,
  slider,
  networkPlayer,
  colorPicker,
  switchWidget,
  divisionLine,
}

extension CustomWidgetTypeExtension on WidgetType {
  WidgetTheme get emptyTheme {
    switch (this) {
      case WidgetType.valueNew:
        return WidgetTheme(
          id: "not set",
          labelTheme: LabelTheme("not set", null, null, null, null),
          valueTheme: LabelTheme("not set", null, null, null, null),
        );
      case WidgetType.switchWidget:
      case WidgetType.button:
      case WidgetType.input:
      case WidgetType.multiselection:
      case WidgetType.colorPicker:
      case WidgetType.slider:
        return WidgetTheme(
          id: "not set",
          labelTheme: LabelTheme("not set", null, null, null, null),
        );
      case WidgetType.divisionLine:
        return WidgetTheme(
          id: "not set",
          dividerTheme: const DividerThemeData(),
        );
      default:
        throw UnimplementedError("Not implemented for $this");
    }
  }

  String get name {
    switch (this) {
      case WidgetType.button:
        return "Button (new)";
      case WidgetType.input:
        return "Input (new)";
      case WidgetType.webViewNew:
        return "Web view (new)";
      case WidgetType.tableNew:
        return "Table (new)";
      case WidgetType.valueNew:
        return "Value (new)";
      case WidgetType.multiselection:
        return "Multiselection (new)";
      case WidgetType.slider:
        return "Slider (new)";
      case WidgetType.networkPlayer:
        return "Network player (new)";
      case WidgetType.colorPicker:
        return "Colorpicker (new)";
      case WidgetType.switchWidget:
        return "Switch (new)";
      case WidgetType.divisionLine:
        return "Line (new)";
      default:
        return toString();
    }
  }
}

abstract class CustomWidgetSettingWidget {
  bool validate();

  CustomWidget get customWidget;

  List<GlobalKey> get showKeys;
}

abstract class CustomWidgetSettingStatelessWidget extends StatelessWidget
    implements CustomWidgetSettingWidget {
  const CustomWidgetSettingStatelessWidget({super.key});
}

abstract class CustomWidgetSettingStatefulWidget extends StatefulWidget
    implements CustomWidgetSettingWidget {
  const CustomWidgetSettingStatefulWidget({super.key});
}
