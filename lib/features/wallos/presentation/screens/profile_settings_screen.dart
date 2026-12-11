import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_api_client.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({required this.controller, super.key});

  final WallosController controller;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstnameCtrl;
  late final TextEditingController _lastnameCtrl;
  late final TextEditingController _emailCtrl;
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _currentPasswordCtrl = TextEditingController();
  late int _mainCurrencyId;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final u = widget.controller.user;
    _firstnameCtrl = TextEditingController(text: u?.firstname ?? '');
    _lastnameCtrl = TextEditingController(text: u?.lastname ?? '');
    _emailCtrl = TextEditingController(text: u?.email ?? '');
    _mainCurrencyId = widget.controller.mainCurrencyId;
  }

  @override
  void dispose() {
    _firstnameCtrl.dispose();
    _lastnameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _currentPasswordCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l = context.l10n;
    final newPass = _passwordCtrl.text;
    final confirmPass = _confirmPasswordCtrl.text;
    if (newPass.isNotEmpty && newPass != confirmPass) {
      setState(() => _error = l.passwordMismatchError);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.controller.updateProfile(
        firstname: _firstnameCtrl.text,
        lastname: _lastnameCtrl.text,
        email: _emailCtrl.text,
        mainCurrencyId: _mainCurrencyId,
        password: newPass.isNotEmpty ? newPass : null,
        confirmPassword: confirmPass.isNotEmpty ? confirmPass : null,
        currentPassword: _currentPasswordCtrl.text.isNotEmpty
            ? _currentPasswordCtrl.text
            : null,
      );
      _passwordCtrl.clear();
      _confirmPasswordCtrl.clear();
      _currentPasswordCtrl.clear();
      _showSnack(l.profileSavedMsg);
    } catch (e) {
      setState(
        () => _error = WallosApiClient.sanitizeErrorMessage(
          e,
          lang: widget.controller.languageCode,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _regenerateApiKey() async {
    final l = context.l10n;
    final w = context.wallos;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l.regenerateApiKeyButton),
        content: Text(l.regenerateApiKeyConfirm),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: w.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.confirmButton),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final key = await widget.controller.regenerateApiKey();
      if (key.isNotEmpty && mounted) {
        _showSnack(l.apiKeyRegeneratedMsg);
      }
    } catch (e) {
      _showSnack(
        WallosApiClient.sanitizeErrorMessage(
          e,
          lang: widget.controller.languageCode,
        ),
      );
    }
  }

  Future<void> _exportJson() async {
    final l = context.l10n;
    try {
      final jsonStr = await widget.controller.exportDataJson();
      await Clipboard.setData(ClipboardData(text: jsonStr));
      _showSnack(l.exportCopiedMsg);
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
        final rawKey = c.serverConfig?.apiKey ?? '';
        final maskedKey = rawKey.length > 8
            ? '${rawKey.substring(0, 4)}••••••••${rawKey.substring(rawKey.length - 4)}'
            : '••••••••';

        return Scaffold(
          appBar: AppBar(title: Text(l.accountAndProfileTitle)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (_error != null) ...<Widget>[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: w.error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _error!,
                              style: TextStyle(color: w.error, fontSize: 12),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextFormField(
                                controller: _firstnameCtrl,
                                decoration: InputDecoration(
                                  labelText: l.firstNameLabel,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _lastnameCtrl,
                                decoration: InputDecoration(
                                  labelText: l.lastNameLabel,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(labelText: l.emailLabel),
                        ),
                        const SizedBox(height: 12),
                        if (c.currencies.isNotEmpty)
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            initialValue:
                                c.currencies.any(
                                  (WallosCurrency item) =>
                                      item.id == _mainCurrencyId,
                                )
                                ? _mainCurrencyId
                                : null,
                            decoration: InputDecoration(
                              labelText: l.mainCurrencyLabel,
                            ),
                            items: c.currencies
                                .map(
                                  (WallosCurrency cur) => DropdownMenuItem<int>(
                                    value: cur.id,
                                    child: Text(
                                      '${cur.code} (${cur.symbol}) - ${cur.name}',
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (int? v) {
                              if (v != null) {
                                setState(() => _mainCurrencyId = v);
                              }
                            },
                          ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordCtrl,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: l.newPasswordOptional,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _confirmPasswordCtrl,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: l.confirmPasswordLabel,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _currentPasswordCtrl,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: l.currentPasswordLabel,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _saving || c.isMutating
                              ? null
                              : _saveProfile,
                          child: Text(_saving ? l.savingButton : l.saveButton),
                        ),
                      ],
                    ),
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
                        l.apiKeySectionTitle,
                        style: TextStyle(
                          color: w.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: w.surfaceHover,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: w.boxBorder),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                maskedKey,
                                style: TextStyle(
                                  color: w.text,
                                  fontFamily: 'monospace',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l.copyButton,
                              onPressed: rawKey.isEmpty
                                  ? null
                                  : () async {
                                      await Clipboard.setData(
                                        ClipboardData(text: rawKey),
                                      );
                                      _showSnack(l.copiedToClipboard);
                                    },
                              icon: const Icon(Icons.copy, size: 18),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: w.error,
                          side: BorderSide(
                            color: w.error.withValues(alpha: 0.4),
                          ),
                        ),
                        onPressed: c.isMutating
                            ? null
                            : () => unawaited(_regenerateApiKey()),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(l.regenerateApiKeyButton),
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
                        l.exportDataTitle,
                        style: TextStyle(
                          color: w.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: c.isMutating
                            ? null
                            : () => unawaited(_exportJson()),
                        icon: const Icon(Icons.download_outlined, size: 18),
                        label: Text(l.exportJsonButton),
                      ),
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
