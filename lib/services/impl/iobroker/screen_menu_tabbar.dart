import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/settings/screen_setting/screen_list/cubit/screen_list_cubit.dart';

import '../../../screen/screen.dart';

class ScreenTabBarPage extends StatelessWidget {
  const ScreenTabBarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ScreenListCubit(screenManager: context.read<ScreenRepository>()),
      child: ScreenTabView(screenManager: context.read<ScreenRepository>()),
    );
  }

  Size get preferredSize => Size.zero;
}

class ScreenTabView extends StatelessWidget {
  final ScreenRepository screenManager;

  const ScreenTabView({super.key, required this.screenManager});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ScreenListCubit>().state;
    return ScreenTabBar(screens: state.screens);
  }
}

class ScreenTabBar extends StatefulWidget {
  final List<Screen> screens;

  const ScreenTabBar({super.key, required this.screens});

  @override
  State<ScreenTabBar> createState() => _ScreenTabBarState();
}

class _ScreenTabBarState extends State<ScreenTabBar>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(vsync: this, length: 2);
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TabBar(
      isScrollable: true,
      controller: _tabController,
      tabs: const [
        Tab(text: "LOL"),
        Tab(text: "LOL"),
      ],
    );
  }
}

class ScreenTab extends StatelessWidget {
  final Screen screen;

  const ScreenTab({super.key, required this.screen});

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: 40,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme.merge(
            data: const IconThemeData(size: 18),
            child: screen.iconWrapper.icon,
          ),
          const SizedBox(width: 6),
          Text(screen.name),
        ],
      ),
    );
  }
}
