import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';

import 'package:smart_home/model/device/device_interface.dart';
import 'package:smart_home/services/device/device_service_interface.dart';
import 'package:smart_home/services/service_container.dart';

class CustomValueWidgetView extends StatefulWidget {
  final CustomValueWidget customValueWidget;
  const CustomValueWidgetView({super.key, required this.customValueWidget});

  @override
  State<CustomValueWidgetView> createState() => _CustomValueWidgetViewState();
}

class _CustomValueWidgetViewState extends State<CustomValueWidgetView> {
  late String title;
  @override
  void initState() {
    title =
        widget.customValueWidget.label == null ||
            widget.customValueWidget.label!.isEmpty
        ? widget.customValueWidget.name
        : widget.customValueWidget.label!;

    super.initState();
  }

  @override
  void didUpdateWidget(covariant CustomValueWidgetView oldWidget) {
    setState(() {
      title =
          widget.customValueWidget.label == null ||
              widget.customValueWidget.label!.isEmpty
          ? widget.customValueWidget.name
          : widget.customValueWidget.label!;
    });
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceStateBloc, DeviceState>(
      buildWhen: (previousState, state) {
        final previousValue = previousState.getValue(
          widget.customValueWidget.dataPoint,
        );
        final currentValue = state.getValue(widget.customValueWidget.dataPoint);
        return previousValue != currentValue;
      },

      builder: (context, state) {
        dynamic value = state.getValue(widget.customValueWidget.dataPoint);
        String stringValue = value.toString();
        if (widget.customValueWidget.valueMapper.containsKey(
          stringValue.trim(),
        )) {
          value = widget.customValueWidget.valueMapper[stringValue.trim()]
              .toString();
        } else {
          if (value is double) {
            value = (value as double).toStringAsFixed(
              widget.customValueWidget.round,
            );
          } else {
            double? parse = double.tryParse(value.toString());
            if (parse != null) {
              value = parse.toStringAsFixed(widget.customValueWidget.round);
            }
          }
        }

        value =
            (widget.customValueWidget.prefix ?? "") +
            value +
            (widget.customValueWidget.suffix ?? "");
        return ListTile(
          visualDensity: VisualDensity.compact,
          onLongPress: () => onLongPress(),
          onTap: onTap,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: widget.customValueWidget.customTheme != null
                      ? (widget.customValueWidget.customTheme)
                            ?.labelTheme
                            ?.textStyle
                      : null,
                ),
              ),
              //TODO add status
              // if (widget.customValueWidget.dataPoint?.device
              //         ?.getDeviceStatus() !=
              //     DeviceStatus.ready)
              //   const Flexible(
              //     child: Text(
              //       " U/A",
              //       style: TextStyle(color: Colors.red),
              //       overflow: TextOverflow.clip,
              //       softWrap: false,
              //       maxLines: 1,
              //     ),
              //   )
            ],
          ),
          //subtitle: dataPoint.device?.getDeviceStatus() != DeviceStatus.ready ? const  Text("U/A", style: TextStyle(color: Colors.red),) : null,
          trailing: value is double
              ? Text(
                  value.toString(),
                  style: const TextStyle(fontSize: 16),
                  overflow: TextOverflow.fade,
                )
              : Container(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: Text(
                    value.toString(),
                    style: const TextStyle(fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
        );
      },
    );
  }

  String getValue(dynamic value) {
    return widget.customValueWidget.valueMapper[value.toString()] ??
        value.toString();
  }

  onLongPress() {
    //TODO Fix
    widget.customValueWidget.customPopupmenu?.tryOpen(context);
  }

  onTap() {
    if (widget.customValueWidget.dataPoint != null) {
      showDialog(
        context: context,
        builder: (context) {
          return _ValueDialog(
            dataPointId: widget.customValueWidget.dataPoint!,
            title: title,
          );
        },
      );
    }
  }
}

class _ValueDialog extends StatelessWidget {
  final String dataPointId;
  final String title;
  const _ValueDialog({required this.dataPointId, required this.title});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Back"),
        ),
      ],
      title: Text(title),
      content: Text(
        context.read<DeviceServiceInterface>().getDeviceValue(
              device: DeviceInterface(id: dataPointId),
            ) ??
            "No value found",
        style: const TextStyle(fontSize: 17),
      ),
    );
  }
}
