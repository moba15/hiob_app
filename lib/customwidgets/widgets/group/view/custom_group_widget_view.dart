import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/custom_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/repository/general_repository.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';

class CustomGroupWidgetView extends StatefulWidget {
  final CustomGroupWidget customGroupWidget;
  const CustomGroupWidgetView({super.key, required this.customGroupWidget});

  @override
  State<CustomGroupWidgetView> createState() => _CustomGroupWidgetViewState();
}

class _CustomGroupWidgetViewState extends State<CustomGroupWidgetView> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.customGroupWidget.isExtended;
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.customGroupWidget;
    final hasMasterSwitch =
        group.masterSwitchType != GroupWidgetMasterSwitchType.none;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExpansionTile(
          onExpansionChanged: (v) {
            setState(() {
              _isExpanded = v;
            });
            if (context.read<GeneralRepository>().vibrateEnabled) {
              HapticFeedback.lightImpact();
            }
          },
          leading: group.iconWrapper == null
              ? null
              : AppIconBadge(icon: group.iconWrapper!.icon),
          initiallyExpanded: group.isExtended,
          textColor: context.colorScheme.onSurface,
          title: Text(
            group.name ?? "No Group Name Set",
            style: context.textTheme.titleMedium?.copyWith(fontSize: 18),
          ),
          trailing: !hasMasterSwitch
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BlocBuilder<DeviceStateBloc, DeviceState>(
                      builder: (context, state) {
                        return Switch(
                          value: group.getMasterSwitchValue(state),
                          onChanged: (v) {
                            group.setMasterSwitchValue(
                              context.read<DeviceStateBloc>(),
                              v,
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(width: AppTokens.spaceXs),
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.expand_more_rounded,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
          children: [
            if (group.templates.isNotEmpty)
              const Divider(
                height: 1,
                indent: AppTokens.spaceLg,
                endIndent: AppTokens.spaceLg,
              ),
            ...group.templates.map((e) {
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
                return const ListTile(title: Text("Error 404"));
              }
            }),
          ],
        ),
      ],
    );
  }
}
