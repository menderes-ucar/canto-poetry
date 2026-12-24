import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app_settings/app_settings.dart' as device_settings;

import '../../../../core/services/notification_service.dart';
import '../../../../injection_container.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/flat_card.dart';
import '../../../../core/widgets/language_picker.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/theme_picker.dart';
import '../../../blocks/presentation/pages/blocked_users_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  Future<void> _changeNotifications(
    BuildContext context,
    bool enabled,
  ) async {
    final cubit = context.read<SettingsCubit>();

    if (!enabled) {
      await cubit.setNotifications(false);
      return;
    }

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('notifications_permission_title')),
        content: Text(context.tr('notifications_permission_message')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('notifications_permission_later')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('notifications_permission_continue')),
          ),
        ],
      ),
    );

    if (accepted != true || !context.mounted) return;

    final granted =
        await sl<NotificationService>().requestPermissionAfterConsent();

    if (!context.mounted) return;

    if (granted) {
      await cubit.setNotifications(true);
      return;
    }

    await cubit.setNotifications(false);

    if (!context.mounted) return;

    final openSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('notifications_permission_denied_title')),
        content: Text(context.tr('notifications_permission_denied_message')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('notifications_permission_later')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('notifications_permission_settings')),
          ),
        ],
      ),
    );

    if (openSettings == true) {
      await device_settings.AppSettings.openAppSettings();
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      message: context.tr('delete_account_confirm'),
      confirmLabel: context.tr('delete_account'),
    );
    if (!ok || !context.mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final auth = context.watch<AuthCubit>().state;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 110),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text(
              context.tr('nav_settings'),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            ),
          ),
          BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, state) {
              final lang = languageByCode(state.languageCode);
              return Column(
                children: [
                  FlatCard(
                    accent: p.accent,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('theme'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 16)),
                        const SizedBox(height: 12),
                        const ThemePicker(),
                      ],
                    ),
                  ),
                  FlatCard(
                    accent: p.accent2,
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading:
                          Text(lang.flag, style: const TextStyle(fontSize: 26)),
                      title: Text(context.tr('language'),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text(lang.nativeName),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        final pick = await showLanguagePicker(
                          context,
                          selected: state.languageCode,
                        );
                        if (pick?.code != null && context.mounted) {
                          context
                              .read<SettingsCubit>()
                              .setLanguage(pick!.code!);
                        }
                      },
                    ),
                  ),
                  FlatCard(
                    accent: p.accent3,
                    padding: EdgeInsets.zero,
                    child: SwitchListTile(
                      secondary: Icon(Icons.notifications_active_rounded,
                          color: p.accent),
                      title: Text(context.tr('notifications'),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text(context.tr('notifications_desc')),
                      value: state.notificationsEnabled,
                      activeColor: p.accent,
                      onChanged: (v) => _changeNotifications(context, v),
                    ),
                  ),
                ],
              );
            },
          ),
          FlatCard(
            accent: p.accent3,
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.block_rounded, color: p.accent),
              title: Text(context.tr('blocked_users'),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute<void>(
                    builder: (_) => const BlockedUsersPage()),
              ),
            ),
          ),
          if (auth.isAdmin)
            FlatCard(
              accent: p.accent,
              padding: EdgeInsets.zero,
              child: ListTile(
                leading:
                    Icon(Icons.admin_panel_settings_rounded, color: p.accent2),
                title: Text(context.tr('admin_panel'),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/admin'),
              ),
            ),
          FlatCard(
            accent: p.accent2,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_rounded),
                  title: Text(context.tr('privacy')),
                  onTap: () => _open(AppConfig.privacyUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.description_rounded),
                  title: Text(context.tr('terms')),
                  onTap: () => _open(AppConfig.termsUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.mail_rounded),
                  title: Text(context.tr('support')),
                  subtitle: const Text(AppConfig.supportEmail),
                  onTap: () => _open('mailto:${AppConfig.supportEmail}'),
                ),
                FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, snap) => ListTile(
                    leading: const Icon(Icons.info_rounded),
                    title: Text(context.tr('version')),
                    trailing: Text(snap.data?.version ?? ''),
                  ),
                ),
              ],
            ),
          ),
          FlatCard(
            accent: p.accent3,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: Text(context.tr('logout'),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  onTap: () => context.read<AuthCubit>().logout(),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_forever_rounded,
                      color: Color(0xFFFF4D6D)),
                  title: Text(
                    context.tr('delete_account'),
                    style: const TextStyle(
                      color: Color(0xFFFF4D6D),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onTap: () => _deleteAccount(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Hesap silmeden önce şifreyi ister ve işlem sürerken bekleme gösterir.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_password.text.isEmpty) {
      setState(() => _error = context.tr('err_required'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = context.read<AuthCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final done = context.tr('account_deleted');

    final failure = await auth.deleteAccount(_password.text);
    if (failure == null) {
      messenger.showSnackBar(SnackBar(content: Text(done)));
      if (mounted && (route?.isCurrent ?? false)) navigator.pop();
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = failureText(context, failure);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text(context.tr('delete_account')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.tr('delete_account_password')),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              enabled: !_busy,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: context.tr('password'),
                errorText: _error,
                errorMaxLines: 3,
              ),
            ),
            if (_busy) ...[
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: _busy ? null : _submit,
            child: Text(
              context.tr('delete_account'),
              style: const TextStyle(color: Color(0xFFFF4D6D)),
            ),
          ),
        ],
      ),
    );
  }
}
