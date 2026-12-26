import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/repository/notification_repository.dart';
import 'package:smart_home/settings/notification_settings/cubit/notification_auth_cubit.dart';
import 'package:smart_home/services/impl/iobroker/notification_service.dart';
import 'package:smart_home/ui/app_primitives.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';
import 'package:smart_home/utils/app_locallization_shortcut.dart';
import 'package:url_launcher/url_launcher.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body: BlocProvider(
        create: (context) => NotificationAuthCubit(
          notificationService: context.read<NotificationServiceImpl>(),
        ),
        child: const _NotificationSettingsBody(),
      ),
    );
  }
}

class _NotificationSettingsBody extends StatefulWidget {
  const _NotificationSettingsBody();

  @override
  State<_NotificationSettingsBody> createState() =>
      __NotificationSettingsBodyState();
}

class __NotificationSettingsBodyState extends State<_NotificationSettingsBody> {
  final TextEditingController _uuidController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStoredSettings();
  }

  Future<void> _loadStoredSettings() async {
    final NotificationServiceImpl service = context
        .read<NotificationServiceImpl>();
    _uuidController.text = service.userUuid;
    _passwordController.text = await service.getPassword();

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _uuidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _dummyStatusLabel(NotificationAuthStatus status) {
    switch (status) {
      case NotificationAuthStatus.loggedOut:
        return "Logged out";
      case NotificationAuthStatus.loggedInAndEnabled:
        return "Logged in and enabled";
      case NotificationAuthStatus.nonAndroid:
        return "Only supported on Android and iOS";
      case NotificationAuthStatus.error:
        return "Error";
    }
  }

  Color _dummyStatusColor(BuildContext context, NotificationAuthStatus status) {
    final semantic = context.semanticColors;
    final cs = context.colorScheme;
    switch (status) {
      case NotificationAuthStatus.loggedOut:
        return semantic.neutralContainer;
      case NotificationAuthStatus.loggedInAndEnabled:
        return semantic.successContainer;
      case NotificationAuthStatus.error:
        return cs.errorContainer;
      case NotificationAuthStatus.nonAndroid:
        return semantic.infoContainer;
    }
  }

  Color _dummyStatusForegroundColor(
    BuildContext context,
    NotificationAuthStatus status,
  ) {
    final semantic = context.semanticColors;
    final cs = context.colorScheme;
    switch (status) {
      case NotificationAuthStatus.loggedOut:
        return semantic.onNeutralContainer;
      case NotificationAuthStatus.loggedInAndEnabled:
        return semantic.onSuccessContainer;
      case NotificationAuthStatus.error:
        return cs.onErrorContainer;
      case NotificationAuthStatus.nonAndroid:
        return semantic.onInfoContainer;
    }
  }

  IconData _dummyStatusIcon(NotificationAuthStatus status) {
    switch (status) {
      case NotificationAuthStatus.loggedOut:
        return Icons.logout_rounded;
      case NotificationAuthStatus.loggedInAndEnabled:
        return Icons.check_circle_outline_rounded;
      case NotificationAuthStatus.error:
        return Icons.error_outline_rounded;
      case NotificationAuthStatus.nonAndroid:
        return Icons.smartphone_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final NotificationServiceImpl notificationManager = context
        .read<NotificationServiceImpl>();
    final NotificationAuthCubit authCubit = context
        .read<NotificationAuthCubit>();
    final bool notificationsEnabled =
        notificationManager.backgroundNotificationsEnabled;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: AppTokens.pagePadding,
      children: [
        SettingsSection(
          children: [
            SwitchListTile(
              value: notificationsEnabled,
              title: Text(
                getAppLocalizations(context).background_notifications,
              ),
              onChanged: (value) async {
                await authCubit.onNotificationsToggle(value);
                if (!mounted) {
                  return;
                }
                setState(() {});
                if (value) {
                  showDialog(
                    context: context,
                    builder: (context) => const _InfoAlertDialog(),
                  );
                }
              },
            ),
          ],
        ),
        if (notificationsEnabled) ...[
          const SizedBox(height: AppTokens.spaceLg),
          SettingsSection(
            title: "Account",
            showDividers: false,
            contentPadding: AppTokens.cardPadding,
            children: [
              TextField(
                controller: _uuidController,
                decoration: const InputDecoration(labelText: "User UUID"),
                onChanged: (value) async {
                  await authCubit.onCredentialsChanged(
                    userUuid: value,
                    password: _passwordController.text,
                  );
                },
              ),
              const SizedBox(height: AppTokens.spaceMd),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password"),
                onChanged: (value) async {
                  await authCubit.onCredentialsChanged(
                    userUuid: _uuidController.text,
                    password: value,
                  );
                },
              ),
              const SizedBox(height: AppTokens.spaceMd),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    await authCubit.login(
                      userUuid: _uuidController.text,
                      password: _passwordController.text,
                    );
                  },
                  icon: const Icon(Icons.login_rounded),
                  label: const Text("Login"),
                ),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              BlocBuilder<NotificationAuthCubit, NotificationAuthStatus>(
                builder: (context, status) {
                  return StatusBanner(
                    icon: _dummyStatusIcon(status),
                    label: "Status: ${_dummyStatusLabel(status)}",
                    backgroundColor: _dummyStatusColor(context, status),
                    foregroundColor: _dummyStatusForegroundColor(
                      context,
                      status,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _InfoAlertDialog extends StatelessWidget {
  const _InfoAlertDialog();

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final semantic = context.semanticColors;
    final bodyStyle = context.textTheme.bodyMedium?.copyWith(
      color: cs.onSurface,
      height: 1.45,
    );

    return AlertDialog(
      icon: Icon(Icons.info_outline_rounded, color: cs.primary),
      title: Text("Important", style: TextStyle(color: cs.error)),
      content: Text.rich(
        TextSpan(
          style: bodyStyle,
          children: [
            const TextSpan(text: "This is a "),
            TextSpan(
              text: "beta",
              style: TextStyle(
                color: semantic.success,
                fontWeight: FontWeight.w700,
              ),
            ),
            const TextSpan(text: " feature! Please read the "),
            TextSpan(
              text: "docs",
              style: TextStyle(
                color: cs.primary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  launchUrl(
                    Uri.https(
                      "github.com",
                      "/moba15/ioBroker.hiob/tree/development/docs",
                    ),
                  );
                },
            ),
            const TextSpan(text: ".\n\n"),
            TextSpan(
              text:
                  "https://github.com/moba15/ioBroker.hiob/tree/development/docs",
              style: context.textTheme.bodySmall?.copyWith(
                color: cs.primary,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  launchUrl(
                    Uri.https(
                      "github.com",
                      "/moba15/ioBroker.hiob/tree/development/docs",
                    ),
                  );
                },
            ),
            const TextSpan(
              text: "\n\nMinimum required Adapter version:\n",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(
              text: "0.0.66-beta.0",
              style: TextStyle(
                color: semantic.warning,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("OK"),
        ),
      ],
    );
  }
}
