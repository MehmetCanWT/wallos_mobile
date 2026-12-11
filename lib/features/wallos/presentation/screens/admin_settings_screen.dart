import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_api_client.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({required this.controller, super.key});

  final WallosController controller;

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  // General & Instance Notifications
  final _maxUsersCtrl = TextEditingController();
  final _serverUrlCtrl = TextEditingController();
  final _allowlistCtrl = TextEditingController();
  final _ntfyServerCtrl = TextEditingController();
  final _gotifyServerCtrl = TextEditingController();
  final _tgTokenCtrl = TextEditingController();
  final _ntfyHeadersCtrl = TextEditingController();
  final _pushoverTokenCtrl = TextEditingController();

  // SMTP
  final _smtpAddrCtrl = TextEditingController();
  final _smtpPortCtrl = TextEditingController();
  final _smtpUserCtrl = TextEditingController();
  final _smtpPassCtrl = TextEditingController();
  final _fromEmailCtrl = TextEditingController();
  String _smtpEncryption = 'none';

  // OIDC
  bool _oidcEnabled = false;
  final _oidcNameCtrl = TextEditingController();
  final _oidcClientIdCtrl = TextEditingController();
  final _oidcClientSecretCtrl = TextEditingController();
  final _oidcAuthUrlCtrl = TextEditingController();
  final _oidcTokenUrlCtrl = TextEditingController();
  final _oidcUserInfoUrlCtrl = TextEditingController();
  final _oidcRedirectUrlCtrl = TextEditingController();
  final _oidcLogoutUrlCtrl = TextEditingController();
  final _oidcIdFieldCtrl = TextEditingController();
  final _oidcScopesCtrl = TextEditingController();
  String _oidcAuthStyle = 'auto';
  bool _oidcAutoCreate = false;
  bool _oidcDisablePassword = false;
  bool _oidcRequireVerified = false;

  bool _syncedAdmin = false;
  bool _syncedOidc = false;

  @override
  void dispose() {
    _maxUsersCtrl.dispose();
    _serverUrlCtrl.dispose();
    _allowlistCtrl.dispose();
    _ntfyServerCtrl.dispose();
    _gotifyServerCtrl.dispose();
    _tgTokenCtrl.dispose();
    _ntfyHeadersCtrl.dispose();
    _pushoverTokenCtrl.dispose();
    _smtpAddrCtrl.dispose();
    _smtpPortCtrl.dispose();
    _smtpUserCtrl.dispose();
    _smtpPassCtrl.dispose();
    _fromEmailCtrl.dispose();
    _oidcNameCtrl.dispose();
    _oidcClientIdCtrl.dispose();
    _oidcClientSecretCtrl.dispose();
    _oidcAuthUrlCtrl.dispose();
    _oidcTokenUrlCtrl.dispose();
    _oidcUserInfoUrlCtrl.dispose();
    _oidcRedirectUrlCtrl.dispose();
    _oidcLogoutUrlCtrl.dispose();
    _oidcIdFieldCtrl.dispose();
    _oidcScopesCtrl.dispose();
    super.dispose();
  }

  void _sync() {
    final a = widget.controller.adminSettings;
    if (a != null && !_syncedAdmin) {
      _syncedAdmin = true;
      _maxUsersCtrl.text = a.maxUsers.toString();
      _serverUrlCtrl.text = a.serverUrl;
      _allowlistCtrl.text = a.localWebhookAllowlist;
      _ntfyServerCtrl.text = a.ntfyServer;
      _gotifyServerCtrl.text = a.gotifyServer;
      _smtpAddrCtrl.text = a.smtpAddress;
      _smtpPortCtrl.text = a.smtpPort.toString();
      _smtpUserCtrl.text = a.smtpUsername;
      _fromEmailCtrl.text = a.fromEmail;
      _smtpEncryption = a.encryption;
    }
    final o = widget.controller.oidcSettings;
    if (o != null && !_syncedOidc) {
      _syncedOidc = true;
      _oidcEnabled = o.enabled;
      _oidcNameCtrl.text = o.name;
      _oidcClientIdCtrl.text = o.clientId;
      _oidcAuthUrlCtrl.text = o.authorizationUrl;
      _oidcTokenUrlCtrl.text = o.tokenUrl;
      _oidcUserInfoUrlCtrl.text = o.userInfoUrl;
      _oidcRedirectUrlCtrl.text = o.redirectUrl;
      _oidcLogoutUrlCtrl.text = o.logoutUrl;
      _oidcIdFieldCtrl.text = o.userIdentifierField;
      _oidcScopesCtrl.text = o.scopes;
      _oidcAuthStyle = o.authStyle;
      _oidcAutoCreate = o.autoCreateUser;
      _oidcDisablePassword = o.passwordLoginDisabled;
      _oidcRequireVerified = o.requireEmailVerified;
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _saveAdminFields(Map<String, String> fields) async {
    final l = context.l10n;
    try {
      await widget.controller.saveAdminSettings(fields);
      _showSnack(l.adminSettingSaved);
    } catch (e) {
      _showSnack(
        WallosApiClient.sanitizeErrorMessage(
          e,
          lang: widget.controller.languageCode,
        ),
      );
    }
  }

  Future<void> _openAddUserDialog() async {
    final l = context.l10n;
    final userCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final adminPassCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l.addUserButton),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: userCtrl,
                decoration: InputDecoration(labelText: l.usernameLabel),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: l.emailLabel),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: InputDecoration(labelText: l.passwordLabel),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: adminPassCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: l.adminCurrentPasswordConfirm,
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.addButton),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await widget.controller.addAdminUser(
          username: userCtrl.text,
          email: emailCtrl.text,
          password: passCtrl.text,
          currentPassword: adminPassCtrl.text,
        );
        _showSnack(l.userAddedMsg);
      } catch (e) {
        _showSnack(
          WallosApiClient.sanitizeErrorMessage(
            e,
            lang: widget.controller.languageCode,
          ),
        );
      }
    }
    userCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    adminPassCtrl.dispose();
  }

  Future<void> _openDeleteUserDialog(WallosAdminUser u) async {
    final l = context.l10n;
    final w = context.wallos;
    final adminPassCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l.confirmDeleteTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l.confirmDeleteMessage(u.username)),
            const SizedBox(height: 12),
            TextField(
              controller: adminPassCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l.adminCurrentPasswordConfirm,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: w.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.deleteButton),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await widget.controller.deleteAdminUser(
          userId: u.id,
          currentPassword: adminPassCtrl.text,
        );
        _showSnack(l.userDeletedMsg);
      } catch (e) {
        _showSnack(
          WallosApiClient.sanitizeErrorMessage(
            e,
            lang: widget.controller.languageCode,
          ),
        );
      }
    }
    adminPassCtrl.dispose();
  }

  Future<void> _runJob(String job) async {
    final l = context.l10n;
    try {
      final out = await widget.controller.runAdminJob(job);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (BuildContext ctx) => AlertDialog(
          title: Text('${l.jobOutputTitle}: $job'),
          content: SingleChildScrollView(child: Text(out.isEmpty ? 'OK' : out)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l.closeButton),
            ),
          ],
        ),
      );
    } catch (e) {
      _showSnack(
        WallosApiClient.sanitizeErrorMessage(
          e,
          lang: widget.controller.languageCode,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final c = widget.controller;

    return ListenableBuilder(
      listenable: c,
      builder: (BuildContext context, _) {
        _sync();
        final admin = c.adminSettings;
        final oidc = c.oidcSettings;
        final users = c.adminUsers;

        return DefaultTabController(
          length: 5,
          child: Scaffold(
            appBar: AppBar(
              title: Text(l.adminSettingsTitle),
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: <Tab>[
                  Tab(text: l.adminTabGeneral),
                  Tab(text: l.adminTabUsers),
                  Tab(text: l.adminTabSmtp),
                  Tab(text: l.adminTabOidc),
                  Tab(text: l.adminTabMaintenance),
                ],
              ),
            ),
            body: TabBarView(
              children: <Widget>[
                _buildGeneralTab(context, w, l, c, admin),
                _buildUsersTab(context, w, l, c, users),
                _buildSmtpTab(context, w, l, c, admin),
                _buildOidcTab(context, w, l, c, oidc),
                _buildMaintenanceTab(context, w, l, c, admin),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGeneralTab(
    BuildContext context,
    WallosPalette w,
    AppStrings l,
    WallosController c,
    WallosAdminSettings? admin,
  ) {
    if (admin == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l.adminLegacyFallbackNote, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        if (admin.currentVersion.isNotEmpty || admin.latestVersion.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  Icon(Icons.info_outline, color: w.main, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Wallos ${admin.currentVersion.isNotEmpty ? admin.currentVersion : c.serverVersion}'
                      '${admin.latestVersion.isNotEmpty ? ' • Latest: ${admin.latestVersion}' : ''}',
                      style: TextStyle(
                        color: w.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _AdminSwitchTile(
                  label: l.allowNewRegistrations,
                  value: admin.registrationsOpen,
                  managedBy: admin.managedBy('registrations_open'),
                  l: l,
                  onChanged: c.isMutating
                      ? null
                      : (bool v) => unawaited(
                          _saveAdminFields(<String, String>{
                            'registrations_open': v ? '1' : '0',
                          }),
                        ),
                ),
                _AdminSwitchTile(
                  label: l.requireEmailVerification,
                  value: admin.requireEmailVerification,
                  managedBy: admin.managedBy('require_email_verification'),
                  l: l,
                  onChanged: c.isMutating
                      ? null
                      : (bool v) => unawaited(
                          _saveAdminFields(<String, String>{
                            'require_email_verification': v ? '1' : '0',
                          }),
                        ),
                ),
                _AdminSwitchTile(
                  label: l.versionUpdateNotifications,
                  value: admin.updateNotification,
                  managedBy: admin.managedBy('update_notification'),
                  l: l,
                  onChanged: c.isMutating
                      ? null
                      : (bool v) => unawaited(
                          _saveAdminFields(<String, String>{
                            'update_notification': v ? '1' : '0',
                          }),
                        ),
                ),
                _AdminSwitchTile(
                  label: l.disablePasswordLogin,
                  value: admin.loginDisabled,
                  managedBy: admin.managedBy('login_disabled'),
                  l: l,
                  onChanged: c.isMutating
                      ? null
                      : (bool v) => unawaited(
                          _saveAdminFields(<String, String>{
                            'login_disabled': v ? '1' : '0',
                          }),
                        ),
                ),
                _AdminSwitchTile(
                  label: l.allowStandardUsersLocalWebhooksLabel,
                  value: admin.allowStandardUsersLocalWebhooks,
                  managedBy: admin.managedBy(
                    'allow_standard_users_local_webhooks',
                  ),
                  l: l,
                  onChanged: c.isMutating
                      ? null
                      : (bool v) => unawaited(
                          _saveAdminFields(<String, String>{
                            'allow_standard_users_local_webhooks': v
                                ? '1'
                                : '0',
                          }),
                        ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _maxUsersCtrl,
                  enabled: !admin.isManaged('max_users'),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l.maxUsersLabel,
                    helperText: admin.isManaged('max_users')
                        ? l.managedByEnvLabel(admin.managedBy('max_users')!)
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _serverUrlCtrl,
                  enabled: !admin.isManaged('server_url'),
                  decoration: InputDecoration(
                    labelText: l.serverUrlAdminLabel,
                    helperText: admin.isManaged('server_url')
                        ? l.managedByEnvLabel(admin.managedBy('server_url')!)
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _allowlistCtrl,
                  enabled: !admin.isManaged(
                    'local_webhook_notifications_allowlist',
                  ),
                  decoration: InputDecoration(
                    labelText: l.localWebhookAllowlistLabel,
                    helperText:
                        admin.isManaged('local_webhook_notifications_allowlist')
                        ? l.managedByEnvLabel(
                            admin.managedBy(
                              'local_webhook_notifications_allowlist',
                            )!,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: c.isMutating
                      ? null
                      : () {
                          final fields = <String, String>{};
                          if (!admin.isManaged('max_users')) {
                            fields['max_users'] =
                                (int.tryParse(_maxUsersCtrl.text.trim()) ?? 100)
                                    .toString();
                          }
                          if (!admin.isManaged('server_url')) {
                            fields['server_url'] = _serverUrlCtrl.text.trim();
                          }
                          if (!admin.isManaged(
                            'local_webhook_notifications_allowlist',
                          )) {
                            fields['local_webhook_notifications_allowlist'] =
                                _allowlistCtrl.text.trim();
                          }
                          unawaited(_saveAdminFields(fields));
                        },
                  child: Text(l.saveButton),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l.instanceNotificationsAdminTitle,
                  style: TextStyle(
                    color: w.text,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _tgTokenCtrl,
                  obscureText: true,
                  enabled: !admin.isManaged('telegram_bot_token'),
                  decoration: InputDecoration(
                    labelText: 'Telegram Bot Token',
                    helperText: admin.telegramBotTokenSet
                        ? l.secretMaskedHelper
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _ntfyServerCtrl,
                  enabled: !admin.isManaged('ntfy_server'),
                  decoration: const InputDecoration(labelText: 'ntfy Server'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _ntfyHeadersCtrl,
                  obscureText: true,
                  enabled: !admin.isManaged('ntfy_headers'),
                  decoration: InputDecoration(
                    labelText: 'ntfy Headers',
                    helperText: admin.ntfyHeadersSet
                        ? l.secretMaskedHelper
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _gotifyServerCtrl,
                  enabled: !admin.isManaged('gotify_server'),
                  decoration: const InputDecoration(labelText: 'Gotify Server'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _pushoverTokenCtrl,
                  obscureText: true,
                  enabled: !admin.isManaged('pushover_token'),
                  decoration: InputDecoration(
                    labelText: 'Pushover Token',
                    helperText: admin.pushoverTokenSet
                        ? l.secretMaskedHelper
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: c.isMutating
                      ? null
                      : () {
                          final fields = <String, String>{};
                          if (!admin.isManaged('ntfy_server')) {
                            fields['ntfy_server'] = _ntfyServerCtrl.text.trim();
                          }
                          if (!admin.isManaged('gotify_server')) {
                            fields['gotify_server'] = _gotifyServerCtrl.text
                                .trim();
                          }
                          if (_tgTokenCtrl.text.trim().isNotEmpty &&
                              !admin.isManaged('telegram_bot_token')) {
                            fields['telegram_bot_token'] = _tgTokenCtrl.text
                                .trim();
                          }
                          if (_ntfyHeadersCtrl.text.trim().isNotEmpty &&
                              !admin.isManaged('ntfy_headers')) {
                            fields['ntfy_headers'] = _ntfyHeadersCtrl.text
                                .trim();
                          }
                          if (_pushoverTokenCtrl.text.trim().isNotEmpty &&
                              !admin.isManaged('pushover_token')) {
                            fields['pushover_token'] = _pushoverTokenCtrl.text
                                .trim();
                          }
                          unawaited(_saveAdminFields(fields));
                        },
                  child: Text(l.saveButton),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUsersTab(
    BuildContext context,
    WallosPalette w,
    AppStrings l,
    WallosController c,
    List<WallosAdminUser> users,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        FilledButton.icon(
          onPressed: c.isMutating
              ? null
              : () => unawaited(_openAddUserDialog()),
          icon: const Icon(Icons.person_add_outlined),
          label: Text(l.addUserButton),
        ),
        const SizedBox(height: 12),
        ...users.map(
          (WallosAdminUser u) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: w.main.withValues(alpha: 0.14),
                  child: Text(
                    u.username.isNotEmpty
                        ? u.username[0].toUpperCase()
                        : '${u.id}',
                    style: TextStyle(
                      color: w.main,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Row(
                  children: <Widget>[
                    Flexible(child: Text(u.username)),
                    if (u.isAdmin) ...<Widget>[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: w.main.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l.adminBadge,
                          style: TextStyle(
                            color: w.main,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                subtitle: Text(u.email.isNotEmpty ? u.email : 'ID #${u.id}'),
                trailing: u.isAdmin
                    ? null
                    : IconButton(
                        tooltip: l.deleteUserTooltip,
                        onPressed: c.isMutating
                            ? null
                            : () => unawaited(_openDeleteUserDialog(u)),
                        icon: Icon(Icons.delete_outline, color: w.error),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSmtpTab(
    BuildContext context,
    WallosPalette w,
    AppStrings l,
    WallosController c,
    WallosAdminSettings? admin,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextField(
                  controller: _smtpAddrCtrl,
                  enabled: !(admin?.isManaged('smtp_address') ?? false),
                  decoration: InputDecoration(labelText: l.smtpAddressLabel),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _smtpPortCtrl,
                        enabled: !(admin?.isManaged('smtp_port') ?? false),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: l.smtpPortLabel),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _smtpEncryption,
                        decoration: InputDecoration(
                          labelText: l.smtpEncryptionLabel,
                        ),
                        items: const <DropdownMenuItem<String>>[
                          DropdownMenuItem<String>(
                            value: 'none',
                            child: Text('None'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'tls',
                            child: Text('TLS'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'ssl',
                            child: Text('SSL'),
                          ),
                        ],
                        onChanged: (admin?.isManaged('encryption') ?? false)
                            ? null
                            : (String? v) {
                                if (v != null) {
                                  setState(() => _smtpEncryption = v);
                                }
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _smtpUserCtrl,
                  enabled: !(admin?.isManaged('smtp_username') ?? false),
                  decoration: InputDecoration(labelText: l.smtpUsernameLabel),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _smtpPassCtrl,
                  obscureText: true,
                  enabled: !(admin?.isManaged('smtp_password') ?? false),
                  decoration: InputDecoration(
                    labelText: l.smtpPasswordLabel,
                    helperText: (admin?.smtpPasswordSet ?? false)
                        ? l.secretMaskedHelper
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _fromEmailCtrl,
                  enabled: !(admin?.isManaged('from_email') ?? false),
                  decoration: InputDecoration(labelText: l.smtpFromEmailLabel),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: c.isMutating
                            ? null
                            : () async {
                                try {
                                  final msg = await c.testAdminSmtp(
                                    _collectSmtpFields(admin),
                                  );
                                  _showSnack(msg);
                                } catch (e) {
                                  _showSnack(
                                    WallosApiClient.sanitizeErrorMessage(
                                      e,
                                      lang: c.languageCode,
                                    ),
                                  );
                                }
                              },
                        child: Text(l.testSmtpButton),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: c.isMutating
                            ? null
                            : () => unawaited(
                                _saveAdminFields(_collectSmtpFields(admin)),
                              ),
                        child: Text(l.saveButton),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Map<String, String> _collectSmtpFields(WallosAdminSettings? admin) {
    final fields = <String, String>{};
    if (!(admin?.isManaged('smtp_address') ?? false)) {
      fields['smtp_address'] = _smtpAddrCtrl.text.trim();
    }
    if (!(admin?.isManaged('smtp_port') ?? false)) {
      fields['smtp_port'] = (int.tryParse(_smtpPortCtrl.text.trim()) ?? 587)
          .toString();
    }
    if (!(admin?.isManaged('encryption') ?? false)) {
      fields['encryption'] = _smtpEncryption;
    }
    if (!(admin?.isManaged('smtp_username') ?? false)) {
      fields['smtp_username'] = _smtpUserCtrl.text.trim();
    }
    if (!(admin?.isManaged('smtp_password') ?? false) &&
        _smtpPassCtrl.text.isNotEmpty) {
      fields['smtp_password'] = _smtpPassCtrl.text;
    }
    if (!(admin?.isManaged('from_email') ?? false)) {
      fields['from_email'] = _fromEmailCtrl.text.trim();
    }
    return fields;
  }

  Widget _buildOidcTab(
    BuildContext context,
    WallosPalette w,
    AppStrings l,
    WallosController c,
    WallosOidcSettings? oidc,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.oidcEnableLabel),
                  value: _oidcEnabled,
                  onChanged: (bool v) => setState(() => _oidcEnabled = v),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _oidcNameCtrl,
                  enabled: !(oidc?.isManaged('name') ?? false),
                  decoration: InputDecoration(
                    labelText: l.oidcProviderNameLabel,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _oidcClientIdCtrl,
                  enabled: !(oidc?.isManaged('client_id') ?? false),
                  decoration: const InputDecoration(labelText: 'Client ID'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _oidcClientSecretCtrl,
                  obscureText: true,
                  enabled: !(oidc?.isManaged('client_secret') ?? false),
                  decoration: InputDecoration(
                    labelText: 'Client Secret',
                    helperText: (oidc?.clientSecretSet ?? false)
                        ? l.secretMaskedHelper
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _oidcAuthUrlCtrl,
                  enabled: !(oidc?.isManaged('authorization_url') ?? false),
                  decoration: const InputDecoration(
                    labelText: 'Authorization URL',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _oidcTokenUrlCtrl,
                  enabled: !(oidc?.isManaged('token_url') ?? false),
                  decoration: const InputDecoration(labelText: 'Token URL'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _oidcUserInfoUrlCtrl,
                  enabled: !(oidc?.isManaged('user_info_url') ?? false),
                  decoration: const InputDecoration(labelText: 'User Info URL'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _oidcRedirectUrlCtrl,
                  enabled: !(oidc?.isManaged('redirect_url') ?? false),
                  decoration: const InputDecoration(labelText: 'Redirect URL'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _oidcLogoutUrlCtrl,
                  enabled: !(oidc?.isManaged('logout_url') ?? false),
                  decoration: const InputDecoration(labelText: 'Logout URL'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _oidcIdFieldCtrl,
                        decoration: const InputDecoration(
                          labelText: 'User Identifier',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _oidcAuthStyle,
                        decoration: const InputDecoration(
                          labelText: 'Auth Style',
                        ),
                        items: const <DropdownMenuItem<String>>[
                          DropdownMenuItem<String>(
                            value: 'auto',
                            child: Text('Auto'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'header',
                            child: Text('Header'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'params',
                            child: Text('Params'),
                          ),
                        ],
                        onChanged: (String? v) {
                          if (v != null) setState(() => _oidcAuthStyle = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _oidcScopesCtrl,
                  decoration: const InputDecoration(labelText: 'Scopes'),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.oidcAutoCreateLabel),
                  value: _oidcAutoCreate,
                  onChanged: (bool v) => setState(() => _oidcAutoCreate = v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.disablePasswordLogin),
                  value: _oidcDisablePassword,
                  onChanged: (bool v) =>
                      setState(() => _oidcDisablePassword = v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.oidcRequireVerifiedEmailLabel),
                  value: _oidcRequireVerified,
                  onChanged: (bool v) =>
                      setState(() => _oidcRequireVerified = v),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: c.isMutating
                      ? null
                      : () async {
                          try {
                            final fields = <String, String>{
                              'oidc_enabled': _oidcEnabled ? '1' : '0',
                              'name': _oidcNameCtrl.text.trim(),
                              'client_id': _oidcClientIdCtrl.text.trim(),
                              if (_oidcClientSecretCtrl.text.trim().isNotEmpty)
                                'client_secret': _oidcClientSecretCtrl.text
                                    .trim(),
                              'authorization_url': _oidcAuthUrlCtrl.text.trim(),
                              'token_url': _oidcTokenUrlCtrl.text.trim(),
                              'user_info_url': _oidcUserInfoUrlCtrl.text.trim(),
                              'redirect_url': _oidcRedirectUrlCtrl.text.trim(),
                              'logout_url': _oidcLogoutUrlCtrl.text.trim(),
                              'user_identifier_field': _oidcIdFieldCtrl.text
                                  .trim(),
                              'scopes': _oidcScopesCtrl.text.trim(),
                              'auth_style': _oidcAuthStyle,
                              'auto_create_user': _oidcAutoCreate ? '1' : '0',
                              'password_login_disabled': _oidcDisablePassword
                                  ? '1'
                                  : '0',
                              'require_email_verified': _oidcRequireVerified
                                  ? '1'
                                  : '0',
                            };
                            await c.saveOidcSettings(fields);
                            _showSnack(l.adminSettingSaved);
                          } catch (e) {
                            _showSnack(
                              WallosApiClient.sanitizeErrorMessage(
                                e,
                                lang: c.languageCode,
                              ),
                            );
                          }
                        },
                  child: Text(l.saveButton),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMaintenanceTab(
    BuildContext context,
    WallosPalette w,
    AppStrings l,
    WallosController c,
    WallosAdminSettings? admin,
  ) {
    const jobs = <String>[
      'checkforupdates',
      'sendnotifications',
      'sendcancellationnotifications',
      'sendresetpasswordemails',
      'sendverificationemails',
      'updateexchange',
      'updatenextpayment',
      'storetotalyearlycost',
      'generaterecommendations',
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l.unusedLogosTitle,
                  style: TextStyle(
                    color: w.text,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.unusedLogosCount(admin?.unusedLogos ?? 0),
                  style: TextStyle(color: w.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: c.isMutating
                      ? null
                      : () async {
                          try {
                            final count = await c.deleteUnusedLogos();
                            _showSnack(l.deletedUnusedLogosMsg(count));
                          } catch (e) {
                            _showSnack(
                              WallosApiClient.sanitizeErrorMessage(
                                e,
                                lang: c.languageCode,
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                  label: Text(l.deleteUnusedLogosButton),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l.cronjobsTitle,
                  style: TextStyle(
                    color: w.text,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                ...jobs.map(
                  (String job) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      job,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                    trailing: OutlinedButton(
                      onPressed: c.isMutating
                          ? null
                          : () => unawaited(_runJob(job)),
                      child: Text(l.runJobButton),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () {
            final base = c.serverConfig?.baseUrl ?? '';
            final uri = Uri.tryParse('$base/admin.php');
            if (uri != null) {
              unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
            }
          },
          icon: const Icon(Icons.open_in_new, size: 18),
          label: Text(l.openWebAdminButton),
        ),
      ],
    );
  }
}

class _AdminSwitchTile extends StatelessWidget {
  const _AdminSwitchTile({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.l,
    this.managedBy,
  });

  final String label;
  final bool value;
  final String? managedBy;
  final AppStrings l;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final isManaged = managedBy != null && managedBy!.isNotEmpty;
    return SwitchListTile.adaptive(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontSize: 14)),
      subtitle: isManaged ? Text(l.managedByEnvLabel(managedBy!)) : null,
      value: value,
      onChanged: isManaged ? null : onChanged,
    );
  }
}
