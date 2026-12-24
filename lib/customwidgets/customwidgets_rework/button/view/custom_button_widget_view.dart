import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/custom_theme/custom_theme.dart';
import 'package:smart_home/customwidgets/custom_theme_for_widget/widget_theme.dart';
//import 'package:flutter_vibrate/flutter_vibrate.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/button/custom_button_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/repository/general_repository.dart';
import 'package:smart_home/services/device/device_service_interface.dart';

class CustomButtonWidgetView extends StatelessWidget {
  final CustomButtonWidget customButtonWidget;

  const CustomButtonWidgetView({super.key, required this.customButtonWidget});

  @override
  Widget build(BuildContext context) {
    if (customButtonWidget.dataPoint == null) {
      return ListTile(
        title: Text(customButtonWidget.labelOrName),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Error Device Not Found")),
          );
        },
      );
    }
    String? dataPointId = customButtonWidget.dataPoint;

    if (dataPointId == null) {
      return SwitchListTile(
        visualDensity: VisualDensity.compact,
        value: false,
        onChanged: (v) => {},
        title: Text(customButtonWidget.name),
        subtitle: const Text("No State found"),
      );
    }
    /*DataPointBloc dataPointBloc =
        context.select<DataPointBloc, DataPointBloc>((e) {
      if (e.dataPoint == customButtonWidget.dataPoint) return e;
      throw ErrorDescription("No datapoint bloc was found");
    });*/

    return BlocBuilder<DeviceStateBloc, DeviceState>(
      builder: (context, state) {
        return CustomButtonWidgetDeviceView(
          text: customButtonWidget.labelOrName,
          buttonLabel: customButtonWidget.buttonLabel ?? "Press",
          dataPointId: customButtonWidget.dataPoint!,
          tryOpenPopup: customButtonWidget.tryOpenPopupmenu,
          customButtonWidgetTheme: customButtonWidget.customTheme,
        );
      },
    );
  }
}

class CustomButtonWidgetDeviceView extends StatefulWidget {
  final String text;
  final String buttonLabel;
  final WidgetTheme? customButtonWidgetTheme;
  final bool Function(BuildContext) tryOpenPopup;
  final String dataPointId;
  const CustomButtonWidgetDeviceView({
    super.key,
    required this.text,
    required this.buttonLabel,
    required this.dataPointId,
    required this.tryOpenPopup,
    required this.customButtonWidgetTheme,
  });

  @override
  State<CustomButtonWidgetDeviceView> createState() =>
      _CustomButtonWidgetDeviceViewState();
}

class _CustomButtonWidgetDeviceViewState
    extends State<CustomButtonWidgetDeviceView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0,
      upperBound: 0.15,
    );

    super.initState();
  }

  @override
  void dispose() {
    _animationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DeviceStateBloc>();

    return BlocBuilder<DeviceStateBloc, DeviceState>(
      buildWhen: (previous, current) =>
          previous.getValue(widget.dataPointId) !=
          current.getValue(widget.dataPointId),
      builder: (context, state) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapDown: (details) => startAnimation(),
          onTapCancel: () => startAnimationRev(),
          child: ListTile(
            onTap: () {
              if (!widget.tryOpenPopup(context)) {
                bloc.add(
                  DeviceControlRequested(
                    value: !(state.getValue(widget.dataPointId) == true),
                    deviceId: widget.dataPointId,
                  ),
                );
                if (context.read<GeneralRepository>().vibrateEnabled) {
                  //    Vibrate.feedback(FeedbackType.light);
                }
              }
            },
            title: Row(
              children: [
                Flexible(
                  child: Text(
                    widget.text,
                    overflow: TextOverflow.clip,
                    style:
                        widget.customButtonWidgetTheme?.labelTheme?.textStyle,
                  ),
                ),
                //TODO add status
                // if (_bloc.dataPoint.device?.getDeviceStatus() !=
                //     DeviceStatus.ready)
                //   const Flexible(
                //     child: Text(
                //       " U/A",
                //       style: TextStyle(color: Colors.red),
                //       overflow: TextOverflow.clip,
                //     ),
                //   )
              ],
            ),
            //subtitle: bloc.dataPoint.device?.getDeviceStatus() != DeviceStatus.ready  ? const  Text("U/A", style: TextStyle(color: Colors.red, fontSize: 12),) : null,
            trailing: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1 - _animationController.value,
                  child: child,
                );
              },
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: const StadiumBorder(),
                ),
                child: Text(widget.buttonLabel),
                onPressed: () async {
                  bloc.add(
                    DeviceControlRequested(
                      value: true,
                      deviceId: widget.dataPointId,
                    ),
                  );
                  if (context.read<GeneralRepository>().vibrateEnabled) {
                    //    Vibrate.feedback(FeedbackType.light);
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void startAnimation() {
    _animationController.forward();
  }

  void startAnimationRev() {
    _animationController.reverse();
  }
}
