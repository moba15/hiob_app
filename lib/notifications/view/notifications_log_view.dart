import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/services/impl/iobroker/notification_service.dart';
import 'package:smart_home/services/notification/custom_notification.dart';
import 'package:smart_home/notifications/bloc/notifications_bloc.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';

class NotificationLogViewScreen extends StatelessWidget {
  const NotificationLogViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    NotificationsBloc bloc = NotificationsBloc(
      notificationService: context.read<NotificationServiceImpl>(),
    );
    bloc.add(NotificationsGetEvent());
    return PopScope(
      onPopInvoked: (didPop) {
        if (didPop) {
          bloc.add(NotificationsReadEvent());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Notifications"),
          actions: [
            IconButton(
              onPressed: () {
                bloc.add(NotificationsDeleteAllEvent());
              },
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
        body: BlocProvider<NotificationsBloc>(
          create: (context) {
            return bloc;
          },
          child: const _NotificationLogBody(),
        ),
      ),
    );
  }
}

class _NotificationLogBody extends StatelessWidget {
  const _NotificationLogBody();

  @override
  Widget build(BuildContext context) {
    NotificationsBloc bloc = context.watch<NotificationsBloc>();
    final cs = context.colorScheme;
    if (bloc.state.customNotification.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 48,
              color: cs.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Text(
              "No Notifications!",
              style: context.textTheme.titleMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }
    List<CustomNotification> notifications = bloc
        .state
        .customNotification
        .reversed
        .toList();
    return ListView.separated(
      padding: AppTokens.pagePadding,
      itemCount: bloc.state.customNotification.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppTokens.spaceSm),
      itemBuilder: (context, index) {
        final item = notifications[index];
        return Dismissible(
          onDismissed: (direction) {
            bloc.add(
              NotificationsRemoveEvent(index: notifications.length - index - 1),
            );
          },
          key: ValueKey(item),
          background: DeleteSwipeBackground(
            alignment: Alignment.centerLeft,
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          secondaryBackground: DeleteSwipeBackground(
            alignment: Alignment.centerRight,
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          child: Card(
            child: ListTile(
              leading: AppIconBadge(
                foregroundColor: item.color,
                icon: const Icon(Icons.notifications_active_outlined),
              ),
              trailing: item.getDateWidget(),
              title: Text(
                item.title ?? "No Title",
                style: TextStyle(
                  color: item.read ? null : cs.primary,
                  fontWeight: item.read ? FontWeight.w500 : FontWeight.w600,
                ),
              ),
              subtitle: Text(item.bodyText ?? "No Body"),
            ),
          ),
        );
      },
    );
  }
}
