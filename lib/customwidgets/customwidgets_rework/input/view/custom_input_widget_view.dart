import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/input/custom_input_widget.dart';

import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/services/device/device_service_interface.dart';

class CustomInputWidgetView extends StatefulWidget {
  final CustomInputWidget customInputWidget;
  const CustomInputWidgetView({super.key, required this.customInputWidget});

  @override
  State<CustomInputWidgetView> createState() => _CustomInputWidgetViewState();
}

class _CustomInputWidgetViewState extends State<CustomInputWidgetView> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void didUpdateWidget(covariant CustomInputWidgetView oldWidget) {
    setState(() {});

    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.customInputWidget.dataPoint == null) {
      return const Text("Device not found");
    }

    /*DataPointBloc bloc context.select<DataPointBloc, DataPointBloc>((value) {
      if (value.dataPoint == customInputWidget.dataPoint) {
        return value;
      }
      throw ErrorDescription("No bloc found for dataPoint");
    });*/
    if (!widget.customInputWidget.fullSize) {
      return Container(
        margin: const EdgeInsets.only(top: 10),
        child: BlocBuilder<DeviceStateBloc, DeviceState>(
          buildWhen: (previous, current) =>
              previous.getValue(widget.customInputWidget.dataPoint) !=
              current.getValue(widget.customInputWidget.dataPoint),
          builder: (context, state) {
            TextEditingController textEditingController =
                TextEditingController();
            if (widget.customInputWidget.customInputDisplayConentType ==
                CustomInputDisplayConentType.value) {
              textEditingController.text = state
                  .getValue(widget.customInputWidget.dataPoint)
                  .toString();
            }
            const onChanged = null;
            final onSubmitted =
                widget.customInputWidget.customInputSendMethod ==
                    CustomInputSendMethod.onSubmitted
                ? send
                : null;
            final hintText =
                widget.customInputWidget.customInputDisplayConentType ==
                    CustomInputDisplayConentType.hintText
                ? state.getValue(widget.customInputWidget.dataPoint).toString()
                : null;
            final String labelText =
                widget.customInputWidget.label == null ||
                    widget.customInputWidget.label!.isEmpty
                ? widget.customInputWidget.name
                : widget.customInputWidget.label!;
            final Text label = Text(
              labelText,
              style:
                  (widget.customInputWidget.customTheme)?.labelTheme?.textStyle,
            );
            return ListTile(
              onLongPress: () {
                widget.customInputWidget.customPopupmenu?.tryOpen(context);
              },
              title: label,
              trailing: FractionallySizedBox(
                widthFactor: 0.4,
                child: TextField(
                  controller: textEditingController,
                  onChanged: (v) => onChanged != null
                      ? onChanged(v, context.read<DeviceStateBloc>())
                      : null,
                  onSubmitted: (v) => onSubmitted != null
                      ? onSubmitted(v, context.read<DeviceStateBloc>())
                      : null,
                  decoration: InputDecoration(
                    hintText: hintText,
                    labelStyle: (widget
                        .customInputWidget
                        .customTheme
                        ?.labelTheme
                        ?.textStyle),
                    labelText: labelText,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
              ),
            );
          },
        ),
      );
    } else {
      return Container(
        margin: const EdgeInsets.only(top: 10),
        child: BlocBuilder<DeviceStateBloc, DeviceState>(
          builder: (context, state) {
            TextEditingController textEditingController =
                TextEditingController();
            if (widget.customInputWidget.customInputDisplayConentType ==
                CustomInputDisplayConentType.value) {
              textEditingController.text = state
                  .getValue(widget.customInputWidget.dataPoint)
                  .toString();
            }
            const onChanged = null;
            final onSubmitted =
                widget.customInputWidget.customInputSendMethod ==
                    CustomInputSendMethod.onSubmitted
                ? send
                : null;
            final hintText =
                widget.customInputWidget.customInputDisplayConentType ==
                    CustomInputDisplayConentType.hintText
                ? state.getValue(widget.customInputWidget.dataPoint).toString()
                : null;
            final Text label =
                widget.customInputWidget.label == null ||
                    widget.customInputWidget.label!.isEmpty
                ? Text(
                    widget.customInputWidget.name,
                    style: (widget.customInputWidget.customTheme)
                        ?.labelTheme
                        ?.textStyle,
                  )
                : Text(
                    widget.customInputWidget.label!,
                    style: (widget.customInputWidget.customTheme)
                        ?.labelTheme
                        ?.textStyle,
                  );
            return TextField(
              controller: textEditingController,
              onChanged: (v) => onChanged != null
                  ? onChanged(v, context.read<DeviceStateBloc>())
                  : null,
              onSubmitted: (v) => onSubmitted != null
                  ? onSubmitted(v, context.read<DeviceStateBloc>())
                  : null,
              decoration: InputDecoration(
                hintText: hintText,
                label: label,
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
            );
          },
        ),
      );
    }
  }

  void send(String value, DeviceStateBloc bloc) {
    bloc.add(
      DeviceControlRequested(
        value: value,
        deviceId: widget.customInputWidget.dataPoint!,
      ),
    );
  }
}
