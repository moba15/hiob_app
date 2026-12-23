import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';

class CustomSwitchWidgetView extends StatefulWidget {
  final CustomSwitchWidget customSwitchWidget;
  const CustomSwitchWidgetView({super.key, required this.customSwitchWidget});

  @override
  State<CustomSwitchWidgetView> createState() => _CustomSwitchWidgetViewState();
}

class _CustomSwitchWidgetViewState extends State<CustomSwitchWidgetView> {
  late String title;

  @override
  void initState() {
    title =
        widget.customSwitchWidget.label == null ||
            widget.customSwitchWidget.label!.isEmpty
        ? widget.customSwitchWidget.name
        : widget.customSwitchWidget.label!;

    super.initState();
  }

  @override
  void didUpdateWidget(covariant CustomSwitchWidgetView oldWidget) {
    setState(() {
      title =
          widget.customSwitchWidget.label == null ||
              widget.customSwitchWidget.label!.isEmpty
          ? widget.customSwitchWidget.name
          : widget.customSwitchWidget.label!;
    });
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceStateBloc, DeviceState>(
      buildWhen: (previous, current) =>
          previous.getValue(widget.customSwitchWidget.dataPoint) !=
          current.getValue(widget.customSwitchWidget.dataPoint),
      builder: (context, state) {
        final bloc = context.read<DeviceStateBloc>();
        final dataPoint = widget.customSwitchWidget.dataPoint;
        return GestureDetector(
          onLongPress: onLongPress,
          child: SwitchListTile(
            title: Text(
              title,
              style:
                  widget.customSwitchWidget.customTheme?.labelTheme?.textStyle,
            ),
            onChanged: dataPoint == null
                ? null
                : (value) {
                    if (value) {
                      bloc.add(
                        DeviceControlRequested(
                          deviceId: dataPoint,
                          value:
                              bool.tryParse(
                                widget.customSwitchWidget.sendIfOn.trim(),
                              ) ??
                              widget.customSwitchWidget.sendIfOn,
                        ),
                      );
                    } else {
                      bloc.add(
                        DeviceControlRequested(
                          deviceId: dataPoint,
                          value:
                              bool.tryParse(
                                widget.customSwitchWidget.sendIfOff.trim(),
                              ) ??
                              widget.customSwitchWidget.sendIfOff,
                        ),
                      );
                    }
                  },
            value:
                widget.customSwitchWidget.sendIfOn ==
                state.getValue(dataPoint).toString(),
          ),
        );
      },
    );
  }

  onLongPress() {
    widget.customSwitchWidget.customPopupmenu?.tryOpen(context);
  }
}
