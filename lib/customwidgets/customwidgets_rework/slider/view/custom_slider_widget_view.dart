import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/custom_theme_for_widget/widget_theme.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/slider/custom_slider_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'dart:math' as math;
import 'package:smart_home/services/device/device_service_interface.dart';
import 'package:smart_home/shapes/sldier/custom_slider_thumb_value.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';

class CustomSliderWidgetView extends StatefulWidget {
  final CustomSliderWidget customSliderWidget;
  const CustomSliderWidgetView({super.key, required this.customSliderWidget});

  @override
  State<CustomSliderWidgetView> createState() => _CustomSliderWidgetViewState();
}

class _CustomSliderWidgetViewState extends State<CustomSliderWidgetView> {
  late WidgetTheme? theme;
  double? _tmpValue;
  bool _currentlyChanging = false;
  @override
  void initState() {
    theme = widget.customSliderWidget.customTheme;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant CustomSliderWidgetView oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.customSliderWidget.dataPoint == null ||
        widget.customSliderWidget.dataPoint!.isEmpty) {
      return const ListTile(title: Text("Data point is required"));
    }

    if (widget.customSliderWidget.step <= 0) {
      return const ListTile(title: Text("Step must be positive"));
    }
    final bloc = context.read<DeviceStateBloc>();
    return BlocBuilder<DeviceStateBloc, DeviceState>(
      buildWhen: (previous, current) =>
          previous.getValue(widget.customSliderWidget.dataPoint) !=
          current.getValue(widget.customSliderWidget.dataPoint),
      builder: (context, state) {
        double min = math.min(
          widget.customSliderWidget.min.toDouble(),
          double.tryParse(
                state.getValue(widget.customSliderWidget.dataPoint).toString(),
              ) ??
              widget.customSliderWidget.min.toDouble(),
        );
        double max = math.max(
          widget.customSliderWidget.max.toDouble(),
          double.tryParse(
                state.getValue(widget.customSliderWidget.dataPoint).toString(),
              ) ??
              widget.customSliderWidget.max.toDouble(),
        );
        int divisons =
            (max.toInt() - min.toInt()) ~/ widget.customSliderWidget.step;

        return ListTile(
          title: Text(
            widget.customSliderWidget.label ?? widget.customSliderWidget.name,
            style: theme?.labelTheme?.textStyle,
          ),
          subtitle: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              thumbShape: CustomSliderThumbValueCircle(
                thumbRadius: 16,
                max: max.toInt(),
                min: min.toInt(),
                textColor: context.colorScheme.onPrimary,
              ),
            ),
            child: Slider(
              value: _getSliderValue(state, min),
              min: min,
              max: max,
              divisions: divisons,
              onChangeStart: (value) {
                _currentlyChanging = true;
              },
              onChangeEnd: (value) {
                setState(() {
                  _currentlyChanging = false;
                });
                if (widget
                        .customSliderWidget
                        .customSliderWidgetUpdateStrategy ==
                    CustomSliderWidgetUpdateStrategy.onFinish) {
                  bloc.add(
                    DeviceControlRequested(
                      value: value,
                      deviceId: widget.customSliderWidget.dataPoint!,
                    ),
                  );
                }
              },
              onChanged: (value) {
                if (widget
                        .customSliderWidget
                        .customSliderWidgetUpdateStrategy ==
                    CustomSliderWidgetUpdateStrategy.onChange) {
                  bloc.add(
                    DeviceControlRequested(
                      value: value,
                      deviceId: widget.customSliderWidget.dataPoint!,
                    ),
                  );
                } else {
                  setState(() {
                    _tmpValue = value;
                  });
                }
              },
              label:
                  (double.tryParse(
                            state
                                .getValue(widget.customSliderWidget.dataPoint)
                                .toString(),
                          ) ??
                          min)
                      .toString(),
            ),
          ),
        );
      },
    );
  }

  double _getSliderValue(DeviceState state, double min) {
    double stateValue =
        (double.tryParse(
          state.getValue(widget.customSliderWidget.dataPoint).toString(),
        ) ??
        min);
    if (_currentlyChanging) {
      return _tmpValue ?? stateValue;
    } else {
      return stateValue;
    }
  }

  onLongPress() {
    widget.customSliderWidget.customPopupmenu?.tryOpen(context);
  }
}
