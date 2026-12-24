import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/input/custom_input_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/ui/app_tokens.dart';

class CustomInputWidgetView extends StatefulWidget {
  final CustomInputWidget customInputWidget;
  const CustomInputWidgetView({super.key, required this.customInputWidget});

  @override
  State<CustomInputWidgetView> createState() => _CustomInputWidgetViewState();
}

class _CustomInputWidgetViewState extends State<CustomInputWidgetView> {
  late final TextEditingController _textEditingController;

  @override
  void initState() {
    super.initState();
    _textEditingController = TextEditingController();
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  void _syncController(dynamic currentValue) {
    if (widget.customInputWidget.customInputDisplayConentType ==
        CustomInputDisplayConentType.value) {
      final text = currentValue?.toString() ?? '';
      if (_textEditingController.text != text) {
        _textEditingController.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataPoint = widget.customInputWidget.dataPoint;
    if (dataPoint == null) {
      return const ListTile(title: Text("Device not found"));
    }

    return BlocSelector<DeviceStateBloc, DeviceState, dynamic>(
      selector: (state) => state.getValue(dataPoint),
      builder: (context, currentValue) {
        _syncController(currentValue);

        final onChanged =
            widget.customInputWidget.customInputSendMethod ==
                CustomInputSendMethod.onChanged
            ? send
            : null;
        final onSubmitted =
            widget.customInputWidget.customInputSendMethod ==
                CustomInputSendMethod.onSubmitted
            ? send
            : null;
        final hintText =
            widget.customInputWidget.customInputDisplayConentType ==
                CustomInputDisplayConentType.hintText
            ? currentValue?.toString()
            : widget.customInputWidget.hintText;
        final String labelText =
            widget.customInputWidget.label == null ||
                widget.customInputWidget.label!.isEmpty
            ? widget.customInputWidget.name
            : widget.customInputWidget.label!;
        final labelStyle =
            widget.customInputWidget.customTheme?.labelTheme?.textStyle;
        final Text label = Text(labelText, style: labelStyle);

        if (!widget.customInputWidget.fullSize) {
          return ListTile(
            onLongPress: () {
              widget.customInputWidget.customPopupmenu?.tryOpen(context);
            },
            title: label,
            trailing: FractionallySizedBox(
              widthFactor: 0.45,
              child: TextField(
                controller: _textEditingController,
                onChanged: onChanged != null
                    ? (v) => onChanged(v, context.read<DeviceStateBloc>())
                    : null,
                onSubmitted: onSubmitted != null
                    ? (v) => onSubmitted(v, context.read<DeviceStateBloc>())
                    : null,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spaceMd,
                    vertical: 10,
                  ),
                  hintText: hintText,
                  suffixText: widget.customInputWidget.suffix,
                ),
              ),
            ),
          );
        }

        return GestureDetector(
          onLongPress: () {
            widget.customInputWidget.customPopupmenu?.tryOpen(context);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spaceLg,
              vertical: AppTokens.spaceMd,
            ),
            child: TextField(
              controller: _textEditingController,
              onChanged: onChanged != null
                  ? (v) => onChanged(v, context.read<DeviceStateBloc>())
                  : null,
              onSubmitted: onSubmitted != null
                  ? (v) => onSubmitted(v, context.read<DeviceStateBloc>())
                  : null,
              decoration: InputDecoration(
                hintText: hintText,
                suffixText: widget.customInputWidget.suffix,
                label: label,
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
            ),
          ),
        );
      },
    );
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
