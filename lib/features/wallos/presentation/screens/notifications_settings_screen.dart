import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_api_client.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({required this.controller, super.key});

  final WallosController controller;

  @override
  State<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends State<NotificationsSettingsScreen> {
  final _daysCtrl = TextEditingController();
  bool _periodSummaryAtStart = false;
  int? _syncedDays;
  bool? _syncedPeriodSummary;

  @override
  void dispose() {
    _daysCtrl.dispose();
    super.dispose();
  }

  void _syncGeneral(WallosNotificationSummary? summary) {
    if (summary == null) return;
    if (_syncedDays != summary.days) {
      _syncedDays = summary.days;
      _daysCtrl.text = summary.days.toString();
    }
    if (_syncedPeriodSummary != summary.periodSummaryAtPeriodStart) {
      _syncedPeriodSummary = summary.periodSummaryAtPeriodStart;
      _periodSummaryAtStart = summary.periodSummaryAtPeriodStart;
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _toggleChannel(String channel, bool enabled) async {
    try {
      await widget.controller.toggleNotificationChannel(
        channel: channel,
        enabled: enabled,
      );
    } catch (e) {
      if (e is WallosApiException &&
          (e.title.toLowerCase().contains('not set up') ||
              (e.details?.toLowerCase().contains('first') ?? false))) {
        if (mounted) {
          await _openChannelEditor(channel, initialEnabled: enabled);
        }
        return;
      }
      _showSnack(
        WallosApiClient.sanitizeErrorMessage(
          e,
          lang: widget.controller.languageCode,
        ),
      );
    }
  }

  Future<void> _openChannelEditor(
    String channel, {
    bool? initialEnabled,
  }) async {
    final existing =
        widget.controller.notificationSummary?.channelMap(channel) ??
        const <String, dynamic>{};
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _ChannelEditorSheet(
        controller: widget.controller,
        channel: channel,
        existing: existing,
        initialEnabled: initialEnabled,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final c = widget.controller;

    const configurableChannels = <(String, String, IconData)>[
      ('email', 'Email', Icons.email_outlined),
      ('discord', 'Discord', Icons.forum_outlined),
      ('telegram', 'Telegram', Icons.send_outlined),
      ('gotify', 'Gotify', Icons.notifications_outlined),
      ('ntfy', 'ntfy', Icons.cell_tower_outlined),
      ('pushover', 'Pushover', Icons.phone_android_outlined),
      ('webhook', 'Webhook', Icons.webhook_outlined),
      ('mattermost', 'Mattermost', Icons.chat_bubble_outline),
      ('pushplus', 'PushPlus', Icons.mark_chat_unread_outlined),
      ('serverchan', 'ServerChan', Icons.campaign_outlined),
    ];

    return ListenableBuilder(
      listenable: c,
      builder: (BuildContext context, _) {
        final summary = c.notificationSummary;
        _syncGeneral(summary);

        return Scaffold(
          appBar: AppBar(title: Text(l.notificationSettingsTitle)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        l.generalNotificationsTitle,
                        style: TextStyle(
                          color: w.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _daysCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l.daysBeforePaymentLabel,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l.periodSummarySwitch,
                          style: const TextStyle(fontSize: 14),
                        ),
                        value: _periodSummaryAtStart,
                        onChanged: (bool v) =>
                            setState(() => _periodSummaryAtStart = v),
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: c.isMutating
                            ? null
                            : () async {
                                final days =
                                    int.tryParse(_daysCtrl.text.trim()) ?? 1;
                                try {
                                  await c.saveNotificationChannel(
                                    channel: 'general',
                                    fields: <String, dynamic>{
                                      'days': days.clamp(0, 60),
                                      'period_summary_at_period_start':
                                          _periodSummaryAtStart ? 1 : 0,
                                    },
                                  );
                                  _showSnack(l.notificationSavedMsg);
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
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        l.notificationChannelsTitle,
                        style: TextStyle(
                          color: w.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...configurableChannels.map((
                        (String, String, IconData) item,
                      ) {
                        final key = item.$1;
                        final label = l.notificationChannelName(item.$2);
                        final enabled = summary?.isChannelEnabled(key) ?? false;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(item.$3, color: w.main),
                          title: Text(label),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Switch.adaptive(
                                value: enabled,
                                onChanged: c.isMutating
                                    ? null
                                    : (bool v) =>
                                          unawaited(_toggleChannel(key, v)),
                              ),
                              IconButton(
                                onPressed: () =>
                                    unawaited(_openChannelEditor(key)),
                                icon: const Icon(Icons.tune, size: 19),
                              ),
                            ],
                          ),
                          onTap: () => unawaited(_openChannelEditor(key)),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChannelEditorSheet extends StatefulWidget {
  const _ChannelEditorSheet({
    required this.controller,
    required this.channel,
    required this.existing,
    this.initialEnabled,
  });

  final WallosController controller;
  final String channel;
  final Map<String, dynamic> existing;
  final bool? initialEnabled;

  @override
  State<_ChannelEditorSheet> createState() => _ChannelEditorSheetState();
}

class _ChannelEditorSheetState extends State<_ChannelEditorSheet> {
  late bool _enabled;
  bool _ignoreSsl = false;
  String _encryption = 'tls';
  final Map<String, TextEditingController> _ctrls =
      <String, TextEditingController>{};
  final Set<String> _secretKeys = <String>{};
  bool _busy = false;
  String? _status;

  List<(String, String, bool)> get _fieldsSpec {
    switch (widget.channel) {
      case 'email':
        return const <(String, String, bool)>[
          ('smtpaddress', 'SMTP Host', false),
          ('smtpport', 'SMTP Port', false),
          ('smtpusername', 'SMTP Username', false),
          ('smtppassword', 'SMTP Password', true),
          ('fromemail', 'From Email', false),
          ('otheremails', 'Other Emails (comma-separated)', false),
        ];
      case 'discord':
        return const <(String, String, bool)>[
          ('url', 'Discord Webhook URL', false),
          ('bot_username', 'Bot Username', false),
          ('bot_avatar', 'Bot Avatar URL', false),
        ];
      case 'telegram':
        return const <(String, String, bool)>[
          ('bot_token', 'Bot Token', true),
          ('chat_id', 'Chat ID', false),
        ];
      case 'gotify':
        return const <(String, String, bool)>[
          ('gotify_url', 'Gotify URL', false),
          ('token', 'App Token', true),
        ];
      case 'ntfy':
        return const <(String, String, bool)>[
          ('host', 'ntfy Host URL', false),
          ('topic', 'Topic', false),
          ('headers', 'Headers (JSON)', true),
        ];
      case 'pushover':
        return const <(String, String, bool)>[
          ('user_key', 'User Key', false),
          ('token', 'API Token', true),
        ];
      case 'webhook':
        return const <(String, String, bool)>[
          ('webhook_url', 'Webhook URL', false),
          ('headers', 'Headers (JSON)', true),
          ('payload', 'Payload (JSON)', false),
          ('cancelation_payload', 'Cancellation Payload (JSON)', false),
        ];
      case 'mattermost':
        return const <(String, String, bool)>[
          ('webhook_url', 'Webhook URL', true),
          ('bot_username', 'Bot Username', false),
          ('bot_icon_emoji', 'Bot Icon Emoji', false),
        ];
      case 'pushplus':
        return const <(String, String, bool)>[('token', 'Token', true)];
      case 'serverchan':
        return const <(String, String, bool)>[('sendkey', 'SendKey', true)];
      default:
        return const <(String, String, bool)>[];
    }
  }

  String _existingValueFor(String fieldKey) {
    final m = widget.existing;
    final alias = switch (fieldKey) {
      'smtpaddress' => m['smtp_address'],
      'smtpport' => m['smtp_port'],
      'smtpusername' => m['smtp_username'],
      'smtppassword' => m['smtp_password'],
      'fromemail' => m['from_email'],
      'otheremails' => m['other_emails'],
      'url' => m['webhook_url'] ?? m['url'],
      'bot_avatar' => m['bot_avatar_url'] ?? m['bot_avatar'],
      'gotify_url' => m['url'] ?? m['host'],
      'webhook_url' => m['url'] ?? m['webhook_url'],
      _ => m[fieldKey],
    };
    final str = alias?.toString().trim() ?? '';
    return str == '********' ? '' : str;
  }

  bool _isMaskedOnServer(String fieldKey) {
    final m = widget.existing;
    final raw = switch (fieldKey) {
      'smtppassword' => m['smtp_password'],
      'gotify_url' => m['url'],
      'webhook_url' => m['webhook_url'] ?? m['url'],
      _ => m[fieldKey],
    };
    return raw?.toString().trim() == '********';
  }

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _enabled =
        widget.initialEnabled ?? (ex['enabled'] == 1 || ex['enabled'] == true);
    _ignoreSsl = ex['ignore_ssl'] == 1 || ex['ignore_ssl'] == true;
    final enc = (ex['encryption']?.toString().trim().toLowerCase() ?? '');
    if (enc == 'none' || enc == 'tls' || enc == 'ssl') {
      _encryption = enc;
    }
    for (final (String key, String _, bool isSecret) in _fieldsSpec) {
      if (isSecret) _secretKeys.add(key);
      _ctrls[key] = TextEditingController(text: _existingValueFor(key));
    }
  }

  @override
  void dispose() {
    for (final ctrl in _ctrls.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _buildPayload() {
    final payload = <String, dynamic>{'enabled': _enabled ? 1 : 0};
    if (widget.channel == 'email') {
      payload['encryption'] = _encryption;
    }
    if (widget.channel == 'gotify' ||
        widget.channel == 'ntfy' ||
        widget.channel == 'webhook') {
      payload['ignore_ssl'] = _ignoreSsl ? 1 : 0;
    }
    for (final entry in _ctrls.entries) {
      final val = entry.value.text.trim();
      if (_secretKeys.contains(entry.key) && val.isEmpty) {
        continue;
      }
      payload[entry.key] = val;
    }
    return payload;
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      await widget.controller.saveNotificationChannel(
        channel: widget.channel,
        fields: _buildPayload(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(
        () => _status = WallosApiClient.sanitizeErrorMessage(
          e,
          lang: widget.controller.languageCode,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _test() async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final msg = await widget.controller.testNotificationChannel(
        channel: widget.channel,
        fields: _buildPayload(),
      );
      setState(() => _status = msg);
    } catch (e) {
      setState(
        () => _status = WallosApiClient.sanitizeErrorMessage(
          e,
          lang: widget.controller.languageCode,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 8,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  widget.channel.toUpperCase(),
                  style: TextStyle(
                    color: w.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.stateLabel),
                  value: _enabled,
                  onChanged: (bool v) => setState(() => _enabled = v),
                ),
                if (widget.channel == 'email') ...<Widget>[
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _encryption,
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
                    onChanged: (String? v) {
                      if (v != null) setState(() => _encryption = v);
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                ..._fieldsSpec.map(((String, String, bool) spec) {
                  final masked = _isMaskedOnServer(spec.$1);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: _ctrls[spec.$1],
                      obscureText: spec.$3,
                      decoration: InputDecoration(
                        labelText: spec.$2,
                        helperText: masked ? l.secretMaskedHelper : null,
                      ),
                    ),
                  );
                }),
                if (widget.channel == 'gotify' ||
                    widget.channel == 'ntfy' ||
                    widget.channel == 'webhook')
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Ignore SSL'),
                    value: _ignoreSsl,
                    onChanged: (bool v) => setState(() => _ignoreSsl = v),
                  ),
                if (_status != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: w.surfaceHover,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: w.boxBorder),
                    ),
                    child: Text(
                      _status!,
                      style: TextStyle(color: w.text, fontSize: 12),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _busy ? null : _test,
                        child: Text(l.testNotificationButton),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _busy ? null : _save,
                        child: Text(_busy ? l.savingButton : l.saveButton),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
