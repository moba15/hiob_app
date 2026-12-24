import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';

import 'package:smart_home/model/device/device_interface.dart';
import 'package:smart_home/services/device/device_service_interface.dart';
import 'package:smart_home/services/service_container.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';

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
        final dynamic rawValue = state.getValue(
          widget.customValueWidget.dataPoint,
        );
        String displayValue = rawValue.toString();
        if (widget.customValueWidget.valueMapper.containsKey(
          displayValue.trim(),
        )) {
          displayValue = widget
              .customValueWidget
              .valueMapper[displayValue.trim()]
              .toString();
        } else {
          if (rawValue is double) {
            displayValue = rawValue.toStringAsFixed(
              widget.customValueWidget.round,
            );
          } else {
            final double? parse = double.tryParse(displayValue);
            if (parse != null) {
              displayValue = parse.toStringAsFixed(
                widget.customValueWidget.round,
              );
            }
          }
        }

        displayValue =
            (widget.customValueWidget.prefix ?? "") +
            displayValue +
            (widget.customValueWidget.suffix ?? "");
        final valueStyle = context.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        return ListTile(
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
          trailing: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: StatusPill(
              label: displayValue,
              textStyle: valueStyle,
              maxLines: rawValue is double ? 1 : 2,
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
      content: SelectionArea(
        child: Text(
          context
                  .read<DeviceServiceInterface>()
                  .getDeviceValue(device: DeviceInterface(id: dataPointId))
                  ?.toString() ??
              "No value found",
          style: context.textTheme.bodyLarge,
        ),
      ),
    );
  }
}
