import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/custom_theme_for_widget/widget_theme.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/multiselection/custom_multiselection_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/ui/app_tokens.dart';

class CustomMultiselectionWidgetView extends StatefulWidget {
  final CustomMultiselectionWidget customMultiselectionWidget;
  const CustomMultiselectionWidgetView({
    super.key,
    required this.customMultiselectionWidget,
  });

  @override
  State<CustomMultiselectionWidgetView> createState() =>
      _CustomMultiselectionWidgetViewState();
}

class _CustomMultiselectionWidgetViewState
    extends State<CustomMultiselectionWidgetView> {
  late String title;
  late WidgetTheme? theme;
  @override
  void initState() {
    title =
        widget.customMultiselectionWidget.label ??
        widget.customMultiselectionWidget.name;
    theme = widget.customMultiselectionWidget.customTheme;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant CustomMultiselectionWidgetView oldWidget) {
    title =
        widget.customMultiselectionWidget.label ??
        widget.customMultiselectionWidget.name;
    theme = widget.customMultiselectionWidget.customTheme;
    setState(() {});
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.customMultiselectionWidget.dataPoint == null ||
        widget.customMultiselectionWidget.dataPoint!.isEmpty) {
      return const ListTile(title: Text("Data point is required"));
    }
    return BlocBuilder<DeviceStateBloc, DeviceState>(
      buildWhen: (previous, current) =>
          previous.getValue(widget.customMultiselectionWidget.dataPoint) !=
          current.getValue(widget.customMultiselectionWidget.dataPoint),
      builder: (context, state) {
        return ListTile(
          onLongPress: () {
            widget.customMultiselectionWidget.customPopupmenu?.tryOpen(context);
          },
          title: Text(title, style: theme?.labelTheme?.textStyle),
          trailing: FractionallySizedBox(
            widthFactor: 0.45,
            child: getDropdown(
              state
                  .getValue(widget.customMultiselectionWidget.dataPoint)
                  .toString(),
            ),
          ),
        );
      },
    );
  }

  Widget getDropdown(String value) {
    final bloc = context.read<DeviceStateBloc>();
    List<String> items = List.of(
      widget.customMultiselectionWidget.selections.values.toList(),
    );
    String? selected = widget.customMultiselectionWidget.selections[value];
    if (selected == null) {
      selected = "Notfound: $value";
      items.add(selected);
    }
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: selected,
      decoration: const InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppTokens.spaceMd,
          vertical: 10,
        ),
      ),
      onChanged: (newValue) {
        String value = "";
        widget.customMultiselectionWidget.selections.forEach((key, v) {
          if (v == newValue) {
            value = key;
          }
        });
        bloc.add(
          DeviceControlRequested(
            value: value,
            deviceId: widget.customMultiselectionWidget.dataPoint!,
          ),
        );
      },
      items: items.map((e) {
        return DropdownMenuItem<String>(
          value: e,
          child: Text(e, overflow: TextOverflow.ellipsis),
        );
      }).toList(),
    );
  }
}
