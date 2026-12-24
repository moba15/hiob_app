import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/repository/general_repository.dart';

class CustomGroupWidgetView extends StatelessWidget {
  final CustomGroupWidget customGroupWidget;
  const CustomGroupWidgetView({super.key, required this.customGroupWidget});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ExpansionTile(
          onExpansionChanged: (v) {
            if (context.read<GeneralRepository>().vibrateEnabled) {
              HapticFeedback.lightImpact();
            }
          },
          leading: customGroupWidget.iconWrapper?.icon,
          initiallyExpanded: customGroupWidget.isExtended,
          textColor: Theme.of(context).colorScheme.onSurface,
          title: Text(
            customGroupWidget.name ?? "No Group Name Set",
            style: const TextStyle(fontSize: 25),
          ),
          trailing:
              customGroupWidget.masterSwitchType ==
                  GroupWidgetMasterSwitchType.none
              ? null
              : BlocBuilder<DeviceStateBloc, DeviceState>(
                  builder: (context, state) {
                    return Switch(
                      value: customGroupWidget.getMasterSwitchValue(state),
                      onChanged: (v) {
                        customGroupWidget.setMasterSwitchValue(
                          context.read<DeviceStateBloc>(),
                          v,
                        );
                      },
                    );
                  },
                ),
          children: customGroupWidget.templates.map((e) {
            if (e is CustomDivisionlineWidget) {
              return KeyedSubtree(key: ValueKey(e.id), child: e.widget);
            } else if (e is CustomGroupWidget) {
              return CustomGroupWidgetView(
                key: ValueKey(e.id),
                customGroupWidget: e,
              );
            } else if (e is CustomWidget) {
              return KeyedSubtree(key: ValueKey(e.id), child: e.widget);
            } else {
              return const Text("Error 404");
            }
          }).toList(),
        ),
      ],
    );
  }
}
