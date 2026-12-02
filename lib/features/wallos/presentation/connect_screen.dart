import 'dart:async';

import 'package:material_ui/material_ui.dart';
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
  final _apiKeyCtrl = TextEditingController();
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    final cfg = widget.controller.serverConfig;
    if (cfg != null) {
      _urlCtrl.text = cfg.baseUrl;
      _apiKeyCtrl.text = cfg.apiKey;
    }
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await widget.controller.connect(
      baseUrl: _urlCtrl.text,
      apiKey: _apiKeyCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final c = widget.controller;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: w.background,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Positioned(
              top: 12,
              right: 16,
              child: IconButton.outlined(
                tooltip: isDark ? 'Açık Mod' : 'Koyu Mod',
                onPressed: () => unawaited(c.toggleLightDark()),
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const Center(child: WallosLogo(height: 36)),
                            const SizedBox(height: 16),
                            Text(
                              'Self-Hosted Wallos Bağlantısı',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: w.text,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Sunucu adresinizi ve Wallos profilinizdeki API anahtarını girin.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: w.textMuted,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 20),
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
                            TextFormField(
                              controller: _urlCtrl,
                              keyboardType: TextInputType.url,
                              autocorrect: false,
                              decoration: const InputDecoration(
                                labelText: 'Sunucu Adresi (URL)',
                                hintText: 'https://wallos.alanadiniz.com',
                                prefixIcon: Icon(Icons.dns_outlined),
                              ),
                              validator: (String? v) =>
                                  (v == null || v.trim().isEmpty)
                                  ? 'Sunucu adresi gerekli'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _apiKeyCtrl,
                              obscureText: _obscureKey,
                              autocorrect: false,
                              decoration: InputDecoration(
                                labelText: 'API Anahtarı',
                                hintText: 'Wallos → Profil → API Key',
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
                                  ? 'API anahtarı gerekli'
                                  : null,
                            ),
                            const SizedBox(height: 18),
                            FilledButton(
                              onPressed: c.isConnecting ? null : _submit,
                              child: c.isConnecting
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Bağlan'),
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
