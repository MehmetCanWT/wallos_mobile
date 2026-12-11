import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/widgets/wallos_logo.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({required this.controller, super.key});

  final WallosController controller;

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _totpCtrl = TextEditingController();
  final _apiKeyCtrl = TextEditingController();
  bool _useApiKeyMode = false;
  bool _obscurePassword = true;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    final cfg = widget.controller.serverConfig;
    if (cfg != null) {
      _urlCtrl.text = cfg.baseUrl;
      _apiKeyCtrl.text = cfg.apiKey;
      if (cfg.apiKey.isNotEmpty) {
        _useApiKeyMode = true;
      }
    }
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _totpCtrl.dispose();
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final c = widget.controller;
    if (_useApiKeyMode) {
      await c.connect(baseUrl: _urlCtrl.text, apiKey: _apiKeyCtrl.text);
    } else {
      await c.loginWithPassword(
        baseUrl: _urlCtrl.text,
        username: _usernameCtrl.text,
        password: _passwordCtrl.text,
        totpCode: _totpCtrl.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final c = widget.controller;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ssoName = c.loginOptions?.ssoName;

    return Scaffold(
      backgroundColor: w.background,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Positioned(
              top: 12,
              right: 16,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  OutlinedButton(
                    onPressed: () => unawaited(
                      c.setLanguageCode(c.languageCode == 'tr' ? 'en' : 'tr'),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      minimumSize: const Size(44, 40),
                    ),
                    child: Text(
                      c.languageCode.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: isDark ? l.lightMode : l.darkMode,
                    onPressed: () => unawaited(c.toggleLightDark()),
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                    ),
                  ),
                ],
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const Center(child: WallosLogo(height: 36)),
                            const SizedBox(height: 16),
                            Text(
                              l.connectTitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: w.text,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l.connectSubtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: w.textMuted,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SegmentedButton<bool>(
                              showSelectedIcon: false,
                              segments: <ButtonSegment<bool>>[
                                ButtonSegment<bool>(
                                  value: false,
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      l.authModePassword,
                                      key: const ValueKey<String>(
                                        'connect_mode_password',
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.person_outline,
                                    size: 16,
                                  ),
                                ),
                                ButtonSegment<bool>(
                                  value: true,
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      l.authModeApiKey,
                                      key: const ValueKey<String>(
                                        'connect_mode_apikey',
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.key_outlined,
                                    size: 16,
                                  ),
                                ),
                              ],
                              selected: <bool>{_useApiKeyMode},
                              onSelectionChanged: (Set<bool> sel) {
                                if (sel.isEmpty) return;
                                setState(() {
                                  _useApiKeyMode = sel.first;
                                  c.clearError();
                                  c.clearTotpRequirement();
                                });
                              },
                            ),
                            const SizedBox(height: 16),
                            if (c.errorMessage != null &&
                                c.errorMessage!.isNotEmpty) ...<Widget>[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: w.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.error_outline,
                                      size: 18,
                                      color: w.error,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        c.errorMessage!,
                                        style: TextStyle(
                                          color: w.error,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (ssoName != null &&
                                ssoName.isNotEmpty) ...<Widget>[
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: w.main.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  l.ssoAvailableNote(ssoName),
                                  style: TextStyle(
                                    color: w.text,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextFormField(
                              key: const ValueKey<String>('connect_url_field'),
                              controller: _urlCtrl,
                              keyboardType: TextInputType.url,
                              autocorrect: false,
                              onEditingComplete: () {
                                if (_urlCtrl.text.trim().isNotEmpty) {
                                  unawaited(
                                    c.checkLoginOptions(_urlCtrl.text.trim()),
                                  );
                                }
                              },
                              decoration: InputDecoration(
                                labelText: l.serverUrlLabel,
                                hintText: l.serverUrlHint,
                                prefixIcon: const Icon(Icons.dns_outlined),
                              ),
                              validator: (String? v) =>
                                  (v == null || v.trim().isEmpty)
                                  ? l.serverUrlRequired
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            if (_useApiKeyMode)
                              TextFormField(
                                key: const ValueKey<String>(
                                  'connect_apikey_field',
                                ),
                                controller: _apiKeyCtrl,
                                obscureText: _obscureKey,
                                autocorrect: false,
                                decoration: InputDecoration(
                                  labelText: l.apiKeyLabel,
                                  hintText: l.apiKeyHint,
                                  prefixIcon: const Icon(Icons.key_outlined),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () => _obscureKey = !_obscureKey,
                                    ),
                                    icon: Icon(
                                      _obscureKey
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (String? v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? l.apiKeyRequired
                                    : null,
                              )
                            else ...<Widget>[
                              TextFormField(
                                key: const ValueKey<String>(
                                  'connect_username_field',
                                ),
                                controller: _usernameCtrl,
                                autocorrect: false,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: l.usernameLabel,
                                  prefixIcon: const Icon(Icons.person_outline),
                                ),
                                validator: (String? v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? l.usernameRequired
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                key: const ValueKey<String>(
                                  'connect_password_field',
                                ),
                                controller: _passwordCtrl,
                                obscureText: _obscurePassword,
                                autocorrect: false,
                                textInputAction: c.requiresTotp
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                                onFieldSubmitted: (_) {
                                  if (!c.requiresTotp) unawaited(_submit());
                                },
                                decoration: InputDecoration(
                                  labelText: l.passwordLabel,
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (String? v) =>
                                    (v == null || v.isEmpty)
                                    ? l.passwordRequired
                                    : null,
                              ),
                              if (c.requiresTotp) ...<Widget>[
                                const SizedBox(height: 14),
                                TextFormField(
                                  key: const ValueKey<String>(
                                    'connect_totp_field',
                                  ),
                                  controller: _totpCtrl,
                                  keyboardType: TextInputType.number,
                                  autocorrect: false,
                                  onFieldSubmitted: (_) => unawaited(_submit()),
                                  decoration: InputDecoration(
                                    labelText: l.totpCodeLabel,
                                    prefixIcon: const Icon(
                                      Icons.verified_user_outlined,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                            const SizedBox(height: 18),
                            FilledButton(
                              key: const ValueKey<String>(
                                'connect_submit_button',
                              ),
                              onPressed: c.isConnecting ? null : _submit,
                              child: c.isConnecting
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(l.connectButton),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
