import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_api_client.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';

class AiSettingsScreen extends StatefulWidget {
  const AiSettingsScreen({required this.controller, super.key});

  final WallosController controller;

  @override
  State<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends State<AiSettingsScreen> {
  final List<_EditableProvider> _providers = <_EditableProvider>[];
  bool _enabled = false;
  String _runSchedule = 'manual';
  int _activeIndex = 0;
  bool _synced = false;

  void _syncFromController() {
    if (_synced) return;
    _synced = true;
    final state = widget.controller.aiState;
    if (state != null) {
      _enabled = state.isEnabled;
      _runSchedule = state.runSchedule;
      for (var i = 0; i < state.providers.length; i++) {
        final p = state.providers[i];
        if (p.selected) _activeIndex = i;
        _providers.add(
          _EditableProvider(
            id: p.id,
            type: p.type,
            model: p.model,
            url: p.url,
            hasApiKey: p.hasApiKey,
          ),
        );
      }
    }
    if (_providers.isEmpty) {
      _providers.add(_EditableProvider());
    }
    if (_activeIndex >= _providers.length) _activeIndex = 0;
  }

  @override
  void dispose() {
    for (final p in _providers) {
      p.dispose();
    }
    super.dispose();
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _fetchModelsFor(int idx) async {
    final p = _providers[idx];
    try {
      final models = await widget.controller.fetchAiModels(
        type: p.type,
        apiKey: p.apiKeyCtrl.text.trim().isNotEmpty
            ? p.apiKeyCtrl.text.trim()
            : null,
        ollamaHost: p.urlCtrl.text.trim().isNotEmpty
            ? p.urlCtrl.text.trim()
            : null,
      );
      if (!mounted) return;
      if (models.isEmpty) {
        _showSnack('0 models');
        return;
      }
      final picked = await showDialog<String>(
        context: context,
        builder: (BuildContext ctx) => SimpleDialog(
          title: Text(context.l10n.aiModelLabel),
          children: models
              .map(
                (String m) => SimpleDialogOption(
                  onPressed: () => Navigator.of(ctx).pop(m),
                  child: Text(m),
                ),
              )
              .toList(),
        ),
      );
      if (picked != null && mounted) {
        setState(() => p.modelCtrl.text = picked);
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

  Future<void> _saveSettings() async {
    final l = context.l10n;
    try {
      final payload = _providers.map((_EditableProvider p) {
        final keyText = p.apiKeyCtrl.text.trim();
        return <String, dynamic>{
          'id': p.id,
          'ai_type': p.type,
          if (keyText.isNotEmpty) 'api_key': keyText,
          'model': p.modelCtrl.text.trim(),
          'ollama_host': p.urlCtrl.text.trim(),
        };
      }).toList();
      await widget.controller.saveAiSettings(
        enabled: _enabled,
        runSchedule: _runSchedule,
        activeProvider: _activeIndex,
        providers: payload,
      );
      _showSnack(l.saveButton);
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
    _syncFromController();

    return ListenableBuilder(
      listenable: c,
      builder: (BuildContext context, _) {
        final recs =
            c.aiState?.recommendations ?? const <WallosAiRecommendation>[];
        return Scaffold(
          appBar: AppBar(title: Text(l.aiAssistantTitle)),
          body: ListView(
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
                        title: Text(l.enableAiSwitch),
                        value: _enabled,
                        onChanged: (bool v) => setState(() => _enabled = v),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _runSchedule,
                        decoration: InputDecoration(
                          labelText: l.aiRunScheduleLabel,
                        ),
                        items: <DropdownMenuItem<String>>[
                          DropdownMenuItem<String>(
                            value: 'manual',
                            child: Text(l.scheduleManual),
                          ),
                          DropdownMenuItem<String>(
                            value: 'weekly',
                            child: Text(l.scheduleWeekly),
                          ),
                          DropdownMenuItem<String>(
                            value: 'monthly',
                            child: Text(l.scheduleMonthly),
                          ),
                        ],
                        onChanged: (String? v) {
                          if (v != null) setState(() => _runSchedule = v);
                        },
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
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              l.aiProvidersTitle,
                              style: TextStyle(
                                color: w.text,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => setState(() {
                              _providers.add(_EditableProvider());
                            }),
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(l.addProviderButton),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...List<Widget>.generate(_providers.length, (int i) {
                        final p = _providers[i];
                        final needsHost =
                            p.type == 'ollama' || p.type == 'openai-compatible';
                        final isActive = _activeIndex == i;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: w.surfaceHover,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isActive ? w.main : w.boxBorder,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  ChoiceChip(
                                    label: Text('#${i + 1}'),
                                    selected: isActive,
                                    onSelected: (_) =>
                                        setState(() => _activeIndex = i),
                                  ),
                                  const Spacer(),
                                  if (_providers.length > 1)
                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _providers.removeAt(i).dispose();
                                          if (_activeIndex >=
                                              _providers.length) {
                                            _activeIndex = 0;
                                          }
                                        });
                                      },
                                      icon: Icon(
                                        Icons.delete_outline,
                                        color: w.error,
                                        size: 19,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: p.type,
                                decoration: InputDecoration(
                                  labelText: l.aiProviderTypeLabel,
                                ),
                                items: const <DropdownMenuItem<String>>[
                                  DropdownMenuItem<String>(
                                    value: 'chatgpt',
                                    child: Text('ChatGPT (OpenAI)'),
                                  ),
                                  DropdownMenuItem<String>(
                                    value: 'gemini',
                                    child: Text('Gemini'),
                                  ),
                                  DropdownMenuItem<String>(
                                    value: 'openrouter',
                                    child: Text('OpenRouter'),
                                  ),
                                  DropdownMenuItem<String>(
                                    value: 'ollama',
                                    child: Text('Ollama'),
                                  ),
                                  DropdownMenuItem<String>(
                                    value: 'openai-compatible',
                                    child: Text('OpenAI Compatible'),
                                  ),
                                ],
                                onChanged: (String? v) {
                                  if (v != null) setState(() => p.type = v);
                                },
                              ),
                              if (p.type != 'ollama') ...<Widget>[
                                const SizedBox(height: 8),
                                TextField(
                                  controller: p.apiKeyCtrl,
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    labelText: l.apiKeyLabel,
                                    helperText: p.hasApiKey
                                        ? l.secretMaskedHelper
                                        : null,
                                  ),
                                ),
                              ],
                              if (needsHost) ...<Widget>[
                                const SizedBox(height: 8),
                                TextField(
                                  controller: p.urlCtrl,
                                  decoration: InputDecoration(
                                    labelText: l.aiHostUrlLabel,
                                    hintText: 'http://localhost:11434',
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: TextField(
                                      controller: p.modelCtrl,
                                      decoration: InputDecoration(
                                        labelText: l.aiModelLabel,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  OutlinedButton(
                                    onPressed: () =>
                                        unawaited(_fetchModelsFor(i)),
                                    child: Text(l.fetchModelsButton),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                      FilledButton(
                        onPressed: c.isMutating
                            ? null
                            : () => unawaited(_saveSettings()),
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
                        l.aiRecommendationsTitle,
                        style: TextStyle(
                          color: w.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: c.isMutating
                            ? null
                            : () async {
                                try {
                                  await c.generateAiRecommendations();
                                } catch (e) {
                                  _showSnack(
                                    WallosApiClient.sanitizeErrorMessage(
                                      e,
                                      lang: c.languageCode,
                                    ),
                                  );
                                }
                              },
                        icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                        label: Text(l.generateRecommendationsButton),
                      ),
                      const SizedBox(height: 12),
                      if (recs.isEmpty)
                        Text(
                          l.noAiRecommendations,
                          style: TextStyle(color: w.textMuted, fontSize: 13),
                        )
                      else
                        ...recs.map(
                          (WallosAiRecommendation rec) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              rec.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: rec.description.isNotEmpty
                                ? Text(rec.description)
                                : null,
                            trailing: IconButton(
                              onPressed: c.isMutating
                                  ? null
                                  : () => unawaited(
                                      c.deleteAiRecommendation(rec.id),
                                    ),
                              icon: const Icon(Icons.delete_outline, size: 18),
                            ),
                          ),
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

class _EditableProvider {
  _EditableProvider({
    this.id = 0,
    this.type = 'chatgpt',
    String model = '',
    String url = '',
    this.hasApiKey = false,
  }) : modelCtrl = TextEditingController(text: model),
       urlCtrl = TextEditingController(text: url),
       apiKeyCtrl = TextEditingController();

  final int id;
  String type;
  final bool hasApiKey;
  final TextEditingController modelCtrl;
  final TextEditingController urlCtrl;
  final TextEditingController apiKeyCtrl;

  void dispose() {
    modelCtrl.dispose();
    urlCtrl.dispose();
    apiKeyCtrl.dispose();
  }
}
