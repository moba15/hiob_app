import 'dart:async';
import 'package:flutter/gestures.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/changelog/view/changelog_view.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/services/cubit/manager_cubit.dart';
import 'package:smart_home/repository/general_repository.dart';
import 'package:smart_home/services/impl/iobroker/notification_service.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/notifications/view/notifications_log_view.dart';
import 'package:smart_home/screen/view/screen_view.dart';
import 'package:smart_home/services/connection/connection_service_interface.dart';
import 'package:smart_home/settings/ioBroker_settings/view/iobroker_settings_page.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:smart_home/utils/blinking_widget.dart';
import 'package:smart_home/view/main/cubit/main_view_cubit.dart';

import '../../screen/screen.dart';
import '../../services/impl/iobroker/screen_menu_tabbar.dart';
import '../../settings/view/main_settings_screen.dart';

const double breakpoint = 800;
const int paneProportion = 70;
const bool useBottomTabBar = true;

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MainScreen();
  }
}

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServiceCubit, ServiceState>(
      builder: (context, state) {
        switch (state.status) {
          case ServiceStatus.loading:
            final cs = context.colorScheme;
            final semantic = context.semanticColors;
            return Scaffold(
              appBar: AppBar(title: const Text("Loading")),
              body: Column(
                children: [
                  const SizedBox(height: AppTokens.spaceXl),
                  const CircularProgressIndicator(),
                  const SizedBox(height: AppTokens.spaceLg),
                  if (state.startupError != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppTokens.spaceLg,
                        0,
                        AppTokens.spaceLg,
                        AppTokens.spaceMd,
                      ),
                      child: StatusBanner(
                        icon: Icons.error_outline_rounded,
                        label: state.startupError!,
                        backgroundColor: cs.errorContainer,
                        foregroundColor: cs.onErrorContainer,
                      ),
                    ),
                  Expanded(
                    child: ListView(
                      padding: AppTokens.pagePadding,
                      children: [
                        if (state.services.isNotEmpty)
                          SettingsSection(
                            children: state.services.map((service) {
                              IconData icon = Icons.circle_outlined;
                              Color color = semantic.neutral;
                              switch (service.status) {
                                case ServiceLoadStatus.pending:
                                  icon = Icons.circle_outlined;
                                  color = semantic.neutral;
                                  break;
                                case ServiceLoadStatus.loading:
                                  icon = Icons.hourglass_bottom_rounded;
                                  color = semantic.warning;
                                  break;
                                case ServiceLoadStatus.loaded:
                                  icon = Icons.check_circle_rounded;
                                  color = semantic.success;
                                  break;
                                case ServiceLoadStatus.failed:
                                  icon = Icons.error_rounded;
                                  color = cs.error;
                                  break;
                              }

                              return ListTile(
                                leading: Icon(icon, color: color),
                                title: Text(service.label),
                                subtitle: service.error == null
                                    ? null
                                    : Text(
                                        service.error!,
                                        style: TextStyle(color: cs.error),
                                      ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          case ServiceStatus.changeLog:
            return ChangeLogScreen();
          default:
            return const MainView();
        }
      },
    );
  }
}

class MainView extends StatelessWidget {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    int numberOfRows = 1;
    /*if (width >= 960.0) {
      numberOfRows = 2;
    }
    if (width >= 1300) {
      numberOfRows = 3;
    }
    if (width < 960.0) {
      numberOfRows = 1;
    }*/
    return BlocProvider(
      create: (context) => MainViewCubit(
        connectionService: context.read<ConnectionServiceInterface>(),
        screenManager: context.read<ScreenRepository>(),
        customWidgetManager: context.read<CustomWidgetRepository>(),
      ),
      child: BlocBuilder<MainViewCubit, MainViewState>(
        builder: (context, state) {
          final generalRepository = context.read<GeneralRepository>();

          return StreamBuilder<int>(
            stream: generalRepository.settingsChangedStreamController.stream,
            initialData: 0,
            builder: (context, _) {
              final useBottomTabBar = generalRepository.useBottomTabBar;

              return DefaultTabController(
                key: ValueKey(state.screens.length),
                length: state.screens.length,
                child: Builder(
                  builder: (context) {
                    final cs = context.colorScheme;
                    final hairline = Theme.of(context).dividerColor;
                    final tabBar = TabBar(
                      tabAlignment: TabAlignment.start,
                      onTap: (i) {},
                      isScrollable: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.spaceMd,
                        vertical: AppTokens.spaceSm,
                      ),
                      labelPadding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.spaceMd,
                      ),
                      dividerColor: useBottomTabBar
                          ? Colors.transparent
                          : hairline,
                      tabs: state.screens
                          .map<ScreenTab>((e) => ScreenTab(screen: e))
                          .toList(),
                    );

                    final PreferredSizeWidget scrollableTabBar = PreferredSize(
                      preferredSize: Size.fromHeight(
                        tabBar.preferredSize.height + AppTokens.spaceLg,
                      ),
                      child: ScrollConfiguration(
                        behavior: const _DesktopTabBarScrollBehavior(),
                        child: tabBar,
                      ),
                    );

                    return Scaffold(
                      appBar: AppBar(
                        centerTitle: true,
                        leading: MainViewAppBarLeading(
                          connectionStatus: state.connectionStatus,
                        ),
                        title: MainViewBarTitle(screens: state.screens),
                        bottom: useBottomTabBar ? null : scrollableTabBar,
                        actions: [
                          StreamBuilder(
                            stream: context
                                .read<NotificationServiceImpl>()
                                .notificationStream,
                            builder: (context, state) {
                              return Badge(
                                isLabelVisible:
                                    context
                                        .read<NotificationServiceImpl>()
                                        .unreadNotifications >
                                    0,
                                label:
                                    context
                                            .read<NotificationServiceImpl>()
                                            .unreadNotifications >
                                        0
                                    ? Text(
                                        "${context.read<NotificationServiceImpl>().unreadNotifications}",
                                      )
                                    : null,
                                child: IconButton(
                                  onPressed: () => {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const NotificationLogViewScreen(),
                                      ),
                                    ),
                                  },
                                  icon: const Icon(
                                    Icons.notifications_outlined,
                                  ),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            onPressed: () => {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MainSettingsScreen(),
                                ),
                              ),
                            },
                            icon: const Icon(Icons.settings_outlined),
                          ),
                          const SizedBox(width: AppTokens.spaceXs),
                        ],
                      ),
                      body: TabBarView(
                        children: state.screens
                            .map(
                              (t) => ScreenView(
                                screen: t,
                                numberOfRows: numberOfRows,
                              ),
                            )
                            .toList(),
                      ),
                      bottomNavigationBar: useBottomTabBar
                          ? DecoratedBox(
                              decoration: BoxDecoration(
                                color: cs.surface,
                                border: Border(
                                  top: BorderSide(
                                    color: hairline,
                                    width: AppTokens.borderWidth,
                                  ),
                                ),
                              ),
                              child: SafeArea(
                                top: false,
                                child: scrollableTabBar,
                              ),
                            )
                          : null,
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DesktopTabBarScrollBehavior extends MaterialScrollBehavior {
  const _DesktopTabBarScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}

class MainViewBarTitle extends StatefulWidget {
  final List<Screen> screens;
  const MainViewBarTitle({super.key, required this.screens});

  @override
  State<MainViewBarTitle> createState() => _MainViewBarTitleState();
}

class _MainViewBarTitleState extends State<MainViewBarTitle> {
  TabController? _tabController;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newController = DefaultTabController.of(context);
    if (!identical(_tabController, newController)) {
      _tabController?.removeListener(_onTabChanged);
      _tabController = newController;
      _index = newController.index;
      _tabController!.addListener(_onTabChanged);
    }
  }

  @override
  void dispose() {
    _tabController?.removeListener(_onTabChanged);
    _tabController = null;
    super.dispose();
  }

  void _onTabChanged() {
    if (!mounted) {
      return;
    }
    final newIndex = _tabController?.index ?? 0;
    if (_index != newIndex) {
      setState(() {
        _index = newIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.screens.isEmpty) {
      return const Text("Empty");
    }
    final safeIndex = _index.clamp(0, widget.screens.length - 1);
    return Text(widget.screens[safeIndex].name);
  }
}

class MainViewAppBarLeading extends StatefulWidget {
  final ConnectionStatus connectionStatus;
  const MainViewAppBarLeading({super.key, required this.connectionStatus});

  @override
  State<MainViewAppBarLeading> createState() => _MainViewAppBarLeadingState();
}

class _MainViewAppBarLeadingState extends State<MainViewAppBarLeading>
    with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return _getAppBarStatus(widget.connectionStatus);
  }

  Widget _getAppBarStatus(ConnectionStatus connectionStatus) {
    final semantic = context.semanticColors;
    final cs = context.colorScheme;
    BlinkingWidget blinkingWidget;
    switch (connectionStatus) {
      case ConnectionStatus.connected:
      case ConnectionStatus.loggedIn:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          disablerAfter: const Duration(seconds: 3),
          invisibleAfter: true,
          child: Icon(Icons.check_circle_rounded, color: semantic.success),
        );
        break;
      case ConnectionStatus.loggingIn:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: Icon(Icons.login_rounded, color: semantic.warning),
        );
        break;
      case ConnectionStatus.loginDeclined:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: Icon(Icons.login_rounded, color: semantic.warning),
        );
        break;
      case ConnectionStatus.newAesKey:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: Icon(Icons.add_moderator_outlined, color: semantic.warning),
        );
        break;
      case ConnectionStatus.wrongAdapterVersion:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: Icon(Icons.update_rounded, color: semantic.warning),
        );
        break;
      case ConnectionStatus.emptyAES:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: Icon(Icons.add_moderator_outlined, color: cs.error),
        );
        break;

      default:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: IconButton(
            icon: Icon(
              Icons.signal_wifi_connected_no_internet_4_outlined,
              color: cs.error,
            ),
            onPressed: () => {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (c) => const IoBrokerSettingsPage()),
              ),
            },
          ),
        );
    }
    return blinkingWidget;
  }
}

class MainViewOld extends StatefulWidget {
  const MainViewOld({super.key});

  @override
  State<MainViewOld> createState() => _MainViewOldState();
}

class _MainViewOldState extends State<MainViewOld>
    with TickerProviderStateMixin {
  late StreamController<int> _controller;
  int numberOfRows = 1;
  late StreamSubscription<ConnectionStatus> _ioConnectionSub;
  bool ioConnected = false;

  late TabController _tabController;

  @override
  void initState() {
    _controller = StreamController.broadcast();
    ioConnected = context
        .read<ConnectionServiceInterface>()
        .getConnectionStatus()
        .isConnected;
    context.read<GeneralRepository>().dialogStreamController.stream.listen((
      event,
    ) {
      showDialog(context: context, builder: event);
    });

    _tabController = TabController(initialIndex: 0, length: 1, vsync: this);

    super.initState();
  }

  int currentTab = 0;

  @override
  void dispose() {
    //_tabController.dispose();
    //_tabController.removeListener(onViewChange);
    _controller.close();
    _ioConnectionSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width >= 960.0) {
      numberOfRows = 2;
    }
    if (width >= 1300) {
      numberOfRows = 3;
    }
    if (width < 960.0) {
      numberOfRows = 1;
    }

    return BlocBuilder<MainViewCubit, MainViewState>(
      bloc: MainViewCubit(
        connectionService: context.read<ConnectionServiceInterface>(),
        screenManager: context.read<ScreenRepository>(),
        customWidgetManager: context.read<CustomWidgetRepository>(),
      ),
      builder: (context, state) {
        List<Screen> screens = state.screens
            .where((element) => element.enabled)
            .toList();
        _tabController = TabController(
          initialIndex: _tabController.index,
          length: screens.length,
          vsync: this,
        );
        _tabController.addListener(() {
          _controller.add(_tabController.index);
        });
        /*if (screens.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
          );
        }*/
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 90,
            centerTitle: true,
            leading: Container(child: _getAppBarStatus(state.connectionStatus)),
            title: screens.isEmpty
                ? const Text("Loading")
                : StreamBuilder<int>(
                    stream: _controller.stream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Text("Error");
                      }
                      return Text(screens[snapshot.data ?? 0].name);
                    },
                  ),
            actions: [
              StreamBuilder(
                stream: context
                    .read<NotificationServiceImpl>()
                    .notificationStream,
                builder: (context, state) {
                  return Badge(
                    isLabelVisible:
                        context
                            .read<NotificationServiceImpl>()
                            .unreadNotifications >
                        0,
                    label:
                        context
                                .read<NotificationServiceImpl>()
                                .unreadNotifications >
                            0
                        ? Text(
                            "${context.read<NotificationServiceImpl>().unreadNotifications}",
                          )
                        : null,
                    child: IconButton(
                      onPressed: () => {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const NotificationLogViewScreen(),
                          ),
                        ),
                      },
                      icon: const Icon(Icons.notifications),
                    ),
                  );
                },
              ),
              IconButton(
                onPressed: () => {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MainSettingsScreen(),
                    ),
                  ),
                },
                icon: const Icon(Icons.settings),
              ),
            ],
            automaticallyImplyLeading: false,
            bottom: TabBar(
              tabAlignment: TabAlignment.start,
              onTap: (i) {
                _controller.add(i);
              },
              indicatorWeight: 3,
              isScrollable: true,
              controller: _tabController,
              tabs: [
                for (int i = 0; i < screens.length; i++)
                  ScreenTab(screen: screens[i]),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: screens
                .map((t) => ScreenView(screen: t, numberOfRows: numberOfRows))
                .toList(),
          ),
        );
      },
    );
  }

  Widget? _getAppBarStatus(ConnectionStatus connectionStatus) {
    BlinkingWidget blinkingWidget;
    switch (connectionStatus) {
      case ConnectionStatus.connected:
      case ConnectionStatus.loggedIn:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          disablerAfter: const Duration(seconds: 3),
          invisibleAfter: true,
          child: const Icon(Icons.done, color: Colors.green),
        );
        break;
      case ConnectionStatus.loggingIn:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: const Icon(Icons.login, color: Colors.orange),
        );
        break;
      case ConnectionStatus.loginDeclined:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: const Icon(Icons.login, color: Colors.orange),
        );
        break;
      case ConnectionStatus.newAesKey:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: const Icon(Icons.add_moderator, color: Colors.yellow),
        );
        break;
      case ConnectionStatus.wrongAdapterVersion:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: const Icon(Icons.update, color: Colors.yellow),
        );
        break;
      case ConnectionStatus.emptyAES:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: const Icon(Icons.add_moderator_outlined, color: Colors.red),
        );
        break;

      default:
        blinkingWidget = BlinkingWidget(
          vsync: this,
          child: IconButton(
            icon: const Icon(
              Icons.signal_wifi_connected_no_internet_4_outlined,
              color: Colors.red,
            ),
            onPressed: () => {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (c) => const IoBrokerSettingsPage()),
              ),
            },
          ),
        );
    }
    return blinkingWidget;
  }
}
