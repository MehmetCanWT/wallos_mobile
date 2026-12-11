import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/utils/format_utils.dart';
import 'package:wallos_mobile/features/wallos/data/icon_search_service.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_api_client.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';
import 'package:wallos_mobile/features/wallos/presentation/screens/admin_settings_screen.dart';
import 'package:wallos_mobile/features/wallos/presentation/screens/ai_settings_screen.dart';
import 'package:wallos_mobile/features/wallos/presentation/screens/notifications_settings_screen.dart';
import 'package:wallos_mobile/features/wallos/presentation/screens/profile_settings_screen.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/icon_search_sheet.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_logo.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({required this.controller, super.key});

  final WallosController controller;

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final _budgetCtrl = TextEditingController();
  final _periodBudgetCtrl = TextEditingController();
  final _secondPaydayCtrl = TextEditingController(text: '15');
  String _budgetPeriodType = 'monthly';
  DateTime? _budgetAnchorDate;
  bool _useCustomPeriod = false;

  final _mainColorCtrl = TextEditingController(text: '#2563EB');
  final _accentColorCtrl = TextEditingController(text: '#93C5FD');
  final _hoverColorCtrl = TextEditingController(text: '#1D4ED8');
  final _customCssCtrl = TextEditingController();
  final _serpApiCtrl = TextEditingController();

  final _folderCtrl = TextEditingController();
  String _folderColor = '#657ff1';
  final _categoryCtrl = TextEditingController();
  final _memberNameCtrl = TextEditingController();
  final _memberEmailCtrl = TextEditingController();

  final _paymentNameCtrl = TextEditingController();
  final _paymentIconCtrl = TextEditingController();

  final _curNameCtrl = TextEditingController();
  final _curSymbolCtrl = TextEditingController();
  final _curCodeCtrl = TextEditingController();
  final _curRateCtrl = TextEditingController(text: '1.0');

  int _fixerProvider = 0;
  final _fixerKeyCtrl = TextEditingController();
  final _maxUsersCtrl = TextEditingController(text: '100');

  double? _syncedBudget;
  double? _syncedPeriodBudget;
  String? _syncedPeriodType;
  String? _syncedCustomCss;
  int? _syncedFixerProvider;
  int? _syncedMaxUsers;
  bool _syncedCustomColors = false;

  static const List<String> _folderPalette = <String>[
    '#657ff1',
    '#16a34a',
    '#f59e0b',
    '#ef4444',
    '#8b5cf6',
    '#06b6d4',
  ];

  @override
  void dispose() {
    _budgetCtrl.dispose();
    _periodBudgetCtrl.dispose();
    _secondPaydayCtrl.dispose();
    _mainColorCtrl.dispose();
    _accentColorCtrl.dispose();
    _hoverColorCtrl.dispose();
    _customCssCtrl.dispose();
    _serpApiCtrl.dispose();
    _folderCtrl.dispose();
    _categoryCtrl.dispose();
    _memberNameCtrl.dispose();
    _memberEmailCtrl.dispose();
    _paymentNameCtrl.dispose();
    _paymentIconCtrl.dispose();
    _curNameCtrl.dispose();
    _curSymbolCtrl.dispose();
    _curCodeCtrl.dispose();
    _curRateCtrl.dispose();
    _fixerKeyCtrl.dispose();
    _maxUsersCtrl.dispose();
    super.dispose();
  }

  void _syncFromController() {
    final c = widget.controller;
    final userBudget = c.user?.budget;
    if (userBudget != null && userBudget != _syncedBudget) {
      _syncedBudget = userBudget;
      _budgetCtrl.text = userBudget > 0 ? userBudget.toStringAsFixed(2) : '';
    }
    final pb = c.periodBudget;
    if (pb != null && pb.periodBudget != _syncedPeriodBudget) {
      _syncedPeriodBudget = pb.periodBudget;
      _periodBudgetCtrl.text = pb.periodBudget > 0
          ? pb.periodBudget.toStringAsFixed(2)
          : '';
    }
    if (pb != null && pb.budgetPeriodType != _syncedPeriodType) {
      _syncedPeriodType = pb.budgetPeriodType;
      _budgetPeriodType = pb.budgetPeriodType;
      _useCustomPeriod = pb.useCustomPeriod;
      _secondPaydayCtrl.text = pb.budgetPeriodSecondDay.toString();
      if (pb.budgetPeriodAnchorDate.isNotEmpty) {
        _budgetAnchorDate = DateTime.tryParse(pb.budgetPeriodAnchorDate);
      }
    }
    if (c.settings.customCss != _syncedCustomCss) {
      _syncedCustomCss = c.settings.customCss;
      _customCssCtrl.text = c.settings.customCss;
    }
    if (!_syncedCustomColors && c.settings.customColors != null) {
      _syncedCustomColors = true;
      final cc = c.settings.customColors!;
      if (cc.mainColor?.isNotEmpty == true) _mainColorCtrl.text = cc.mainColor!;
      if (cc.accentColor?.isNotEmpty == true) {
        _accentColorCtrl.text = cc.accentColor!;
      }
      if (cc.hoverColor?.isNotEmpty == true) {
        _hoverColorCtrl.text = cc.hoverColor!;
      }
    }
    final fx = c.fixerConfig;
    if (fx != null && fx.provider != _syncedFixerProvider) {
      _syncedFixerProvider = fx.provider;
      _fixerProvider = fx.provider;
    }
    final admin = c.adminSettings;
    if (admin != null && admin.maxUsers != _syncedMaxUsers) {
      _syncedMaxUsers = admin.maxUsers;
      _maxUsersCtrl.text = admin.maxUsers.toString();
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Color _parseHex(String hex, Color fallback) {
    final clean = hex.trim().replaceFirst('#', '');
    if (clean.length == 6) {
      final parsed = int.tryParse('FF$clean', radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }

  Future<void> _pickIconForPaymentMethod() async {
    final url = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => IconSearchSheet(
        service: widget.controller.iconSearchService,
        controller: widget.controller,
        initialQuery: _paymentNameCtrl.text.trim(),
        initialSource: widget.controller.preferredIconSource,
      ),
    );
    if (url != null && url.isNotEmpty && mounted) {
      setState(() => _paymentIconCtrl.text = url);
    }
  }

  Future<void> _openWebPath(String path) async {
    final base = widget.controller.serverConfig?.baseUrl ?? '';
    final uri = Uri.tryParse('$base$path');
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _editCurrencyDialog(WallosCurrency cur) async {
    final l = context.l10n;
    final nameCtrl = TextEditingController(text: cur.name);
    final codeCtrl = TextEditingController(text: cur.code);
    final symCtrl = TextEditingController(text: cur.symbol);
    final rateCtrl = TextEditingController(text: cur.rate.toString());
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l.editButton),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: l.currencyNameLabel),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: codeCtrl,
              decoration: InputDecoration(labelText: l.currencyCodeLabel),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: symCtrl,
              decoration: InputDecoration(labelText: l.currencySymbolLabel),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: rateCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l.currencyRateLabel),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.saveButton),
          ),
        ],
      ),
    );
    if (ok == true) {
      final rate =
          double.tryParse(rateCtrl.text.replaceAll(',', '.').trim()) ??
          cur.rate;
      await widget.controller.editCurrency(
        id: cur.id,
        name: nameCtrl.text,
        symbol: symCtrl.text,
        code: codeCtrl.text,
        rate: rate,
      );
    }
    nameCtrl.dispose();
    codeCtrl.dispose();
    symCtrl.dispose();
    rateCtrl.dispose();
  }

  Future<void> _editCategoryDialog(WallosCategory cat) async {
    final l = context.l10n;
    final ctrl = TextEditingController(text: cat.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l.editButton),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: l.categoryLabel),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.saveButton),
          ),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      await widget.controller.editCategory(id: cat.id, name: ctrl.text);
    }
    ctrl.dispose();
  }

  Future<void> _editMemberDialog(WallosHouseholdMember member) async {
    final l = context.l10n;
    final nameCtrl = TextEditingController(text: member.name);
    final emailCtrl = TextEditingController(text: member.email);
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l.editButton),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: l.memberNameLabel),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: emailCtrl,
              decoration: InputDecoration(labelText: l.emailOptionalLabel),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.saveButton),
          ),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      await widget.controller.editHouseholdMember(
        id: member.id,
        name: nameCtrl.text,
        email: emailCtrl.text,
      );
    }
    nameCtrl.dispose();
    emailCtrl.dispose();
  }

  Future<void> _editFolderDialog(WallosFolder folder) async {
    final l = context.l10n;
    final nameCtrl = TextEditingController(text: folder.name);
    var color = folder.color;
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext dlgCtx, StateSetter setDlgState) => AlertDialog(
          title: Text(l.editButton),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: l.folderLabel),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: _folderPalette.map((String hex) {
                  final selected = color.toLowerCase() == hex.toLowerCase();
                  return InkWell(
                    onTap: () => setDlgState(() => color = hex),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _parseHex(hex, Colors.blue),
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(color: Colors.white, width: 2.5)
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l.cancelButton),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l.saveButton),
            ),
          ],
        ),
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      await widget.controller.editFolder(
        id: folder.id,
        name: nameCtrl.text,
        color: color,
      );
    }
    nameCtrl.dispose();
  }

  Future<void> _editPaymentMethodDialog(WallosPaymentMethod pm) async {
    final l = context.l10n;
    final nameCtrl = TextEditingController(text: pm.name);
    final iconCtrl = TextEditingController(text: pm.icon);
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l.editButton),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: l.paymentMethodLabel),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: iconCtrl,
              decoration: InputDecoration(labelText: l.iconUrlOptionalLabel),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.saveButton),
          ),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      await widget.controller.editPaymentMethod(
        id: pm.id,
        name: nameCtrl.text,
        iconUrl: iconCtrl.text,
      );
    }
    nameCtrl.dispose();
    iconCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _syncFromController();
    final w = context.wallos;
    final l = context.l10n;
    final c = widget.controller;
    final lang = c.languageCode;
    final s = c.settings;
    final baseUrl = c.serverConfig?.baseUrl ?? '';

    final accentChoices = <(String, String, Color)>[
      ('blue', l.accentName('blue'), const Color(0xFF2563EB)),
      ('green', l.accentName('green'), const Color(0xFF6B8E23)),
      ('purple', l.accentName('purple'), const Color(0xFF6D4AFF)),
      ('red', l.accentName('red'), const Color(0xFFF45A40)),
      ('yellow', l.accentName('yellow'), const Color(0xFFFFAE00)),
      ('custom', l.accentName('custom'), const Color(0xFF64748B)),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: <Widget>[
        // Account, Notifications, AI Quick Hub
        Card(
          child: Column(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.person_outline, color: w.main),
                title: Text(
                  l.accountAndProfileTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  l.profileSubtitle,
                  style: TextStyle(color: w.textMuted, fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => unawaited(
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProfileSettingsScreen(controller: c),
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.notifications_active_outlined,
                  color: w.main,
                ),
                title: Text(
                  l.notificationSettingsTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  l.notificationsHubSubtitle,
                  style: TextStyle(color: w.textMuted, fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => unawaited(
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          NotificationsSettingsScreen(controller: c),
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.auto_awesome_outlined, color: w.main),
                title: Text(
                  l.aiAssistantTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  l.aiHubSubtitle,
                  style: TextStyle(color: w.textMuted, fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => unawaited(
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AiSettingsScreen(controller: c),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (c.isAdmin) ...<Widget>[
          const SizedBox(height: 14),
          _SettingsSectionCard(
            title: l.adminSettingsTitle,
            icon: Icons.admin_panel_settings_outlined,
            children: <Widget>[
              if (c.adminSettings != null) ...<Widget>[
                _SettingSwitch(
                  label: l.allowNewRegistrations,
                  value: c.adminSettings!.registrationsOpen,
                  onChanged: (bool v) => unawaited(
                    c.updateAdminSetting('registrations_open', v ? '1' : '0'),
                  ),
                ),
                _SettingSwitch(
                  label: l.requireEmailVerification,
                  value: c.adminSettings!.requireEmailVerification,
                  onChanged: (bool v) => unawaited(
                    c.updateAdminSetting(
                      'require_email_verification',
                      v ? '1' : '0',
                    ),
                  ),
                ),
                _SettingSwitch(
                  label: l.versionUpdateNotifications,
                  value: c.adminSettings!.updateNotification,
                  onChanged: (bool v) => unawaited(
                    c.updateAdminSetting('update_notification', v ? '1' : '0'),
                  ),
                ),
                _SettingSwitch(
                  label: l.disablePasswordLogin,
                  value: c.adminSettings!.loginDisabled,
                  onChanged: (bool v) => unawaited(
                    c.updateAdminSetting('login_disabled', v ? '1' : '0'),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _maxUsersCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: l.maxUsersLabel),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: c.isMutating
                          ? null
                          : () async {
                              final maxU =
                                  int.tryParse(_maxUsersCtrl.text.trim()) ??
                                  100;
                              await c.updateAdminSetting(
                                'max_users',
                                maxU.toString(),
                              );
                              _showSnack(l.adminSettingSaved);
                            },
                      child: Text(l.saveButton),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => unawaited(
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AdminSettingsScreen(controller: c),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.admin_panel_settings, size: 18),
                  label: Text(l.openFullAdminPanel),
                ),
              ] else ...<Widget>[
                Text(
                  l.adminLegacyFallbackNote,
                  style: TextStyle(color: w.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => unawaited(_openWebPath('/admin.php')),
                  icon: const Icon(Icons.open_in_new, size: 17),
                  label: Text(l.openWebAdminButton),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.appearanceAndThemeTitle,
          icon: Icons.palette_outlined,
          children: <Widget>[
            Text(
              l.languageLabel,
              style: TextStyle(
                color: w.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: <ButtonSegment<String>>[
                ButtonSegment<String>(
                  value: 'en',
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l.languageEnglish),
                  ),
                  icon: const Icon(Icons.language, size: 16),
                ),
                ButtonSegment<String>(
                  value: 'tr',
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l.languageTurkish),
                  ),
                  icon: const Icon(Icons.translate, size: 16),
                ),
              ],
              selected: <String>{c.languageCode},
              onSelectionChanged: (Set<String> sel) {
                if (sel.isNotEmpty) {
                  unawaited(c.setLanguageCode(sel.first));
                }
              },
            ),
            const SizedBox(height: 16),
            Text(
              l.themeModeLabel,
              style: TextStyle(
                color: w.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.system,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l.themeSystem),
                  ),
                  icon: const Icon(Icons.brightness_auto_outlined, size: 16),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l.themeLight),
                  ),
                  icon: const Icon(Icons.light_mode_outlined, size: 16),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l.themeDark),
                  ),
                  icon: const Icon(Icons.dark_mode_outlined, size: 16),
                ),
              ],
              selected: <ThemeMode>{c.themeMode},
              onSelectionChanged: (Set<ThemeMode> sel) {
                if (sel.isNotEmpty) {
                  unawaited(c.setThemeMode(sel.first));
                }
              },
            ),
            const SizedBox(height: 16),
            Text(
              l.accentColorLabel,
              style: TextStyle(
                color: w.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: accentChoices.map(((String, String, Color) item) {
                final selected = s.colorTheme == item.$1;
                return InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => unawaited(c.updateColorTheme(item.$1)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? item.$3.withValues(alpha: 0.14)
                          : w.surfaceHover,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: selected ? item.$3 : w.boxBorder,
                        width: selected ? 1.6 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: item.$3,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.$2,
                          style: TextStyle(
                            color: w.text,
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            if (s.colorTheme == 'custom') ...<Widget>[
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _mainColorCtrl,
                      decoration: InputDecoration(
                        labelText: l.customMainColorLabel,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _accentColorCtrl,
                      decoration: InputDecoration(
                        labelText: l.customAccentColorLabel,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _hoverColorCtrl,
                      decoration: InputDecoration(
                        labelText: l.customHoverColorLabel,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  await c.updateCustomColors(
                    mainHex: _mainColorCtrl.text,
                    accentHex: _accentColorCtrl.text,
                    hoverHex: _hoverColorCtrl.text,
                  );
                  _showSnack(l.customColorsSaved);
                },
                child: Text(l.saveCustomColors),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _customCssCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l.customCssLabel,
                hintText: 'body { ... }',
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: () async {
                  await c.updateCustomCss(_customCssCtrl.text);
                  _showSnack(l.customCssSaved);
                },
                child: Text(l.saveCss),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.iconLogoSettingsTitle,
          icon: Icons.image_search_outlined,
          children: <Widget>[
            _SettingSwitch(
              label: l.removeLogoBackground,
              value: s.removeBackground,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('remove_background', v)),
            ),
            _SettingSwitch(
              label: l.squareLogoFrames,
              value: s.squareIcons,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('square_icons', v)),
            ),
            const SizedBox(height: 10),
            Text(
              l.defaultIconSource,
              style: TextStyle(
                color: w.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                ChoiceChip(
                  label: Text(l.all),
                  selected: c.preferredIconSource == IconSearchSource.all,
                  onSelected: (_) =>
                      c.setPreferredIconSource(IconSearchSource.all),
                ),
                ChoiceChip(
                  label: const Text('selfh.st'),
                  selected: c.preferredIconSource == IconSearchSource.selfhst,
                  onSelected: (_) =>
                      c.setPreferredIconSource(IconSearchSource.selfhst),
                ),
                ChoiceChip(
                  label: const Text('Dashboard Icons'),
                  selected:
                      c.preferredIconSource == IconSearchSource.dashboardIcons,
                  onSelected: (_) =>
                      c.setPreferredIconSource(IconSearchSource.dashboardIcons),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: () => unawaited(
                    showModalBottomSheet<String>(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      showDragHandle: true,
                      builder: (_) => IconSearchSheet(
                        service: c.iconSearchService,
                        controller: c,
                        initialSource: c.preferredIconSource,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.search, size: 17),
                  label: Text(l.openIconFinder),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    c.iconSearchService.clearCache();
                    _showSnack(l.iconCacheCleared);
                  },
                  icon: const Icon(Icons.cleaning_services_outlined, size: 17),
                  label: Text(l.clearCache),
                ),
              ],
            ),
            const Divider(height: 22),
            TextField(
              controller: _serpApiCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l.serpApiKeyLabel,
                hintText: c.googleLogoSearchConfigured
                    ? l.serpApiSavedHint
                    : l.enterApiKeyHint,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: c.isMutating
                    ? null
                    : () async {
                        try {
                          await c.saveGoogleSearchKey(_serpApiCtrl.text);
                          _serpApiCtrl.clear();
                          _showSnack(l.serpApiSavedMsg);
                        } catch (e) {
                          _showSnack(
                            WallosApiClient.sanitizeErrorMessage(
                              e,
                              lang: c.languageCode,
                            ),
                          );
                        }
                      },
                child: Text(l.saveSerpApiButton),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.displaySettingsTitle,
          icon: Icons.tune_outlined,
          children: <Widget>[
            _SettingSwitch(
              label: l.showMonthlyEquivalent,
              value: s.monthlyPrice,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('monthly_price', v)),
            ),
            _SettingSwitch(
              label: l.convertToMainCurrency,
              value: s.convertCurrency,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('convert_currency', v)),
            ),
            _SettingSwitch(
              label: l.showOriginalInParens,
              value: s.showOriginalPrice,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('show_original_price', v)),
            ),
            _SettingSwitch(
              label: l.showCycleProgress,
              value: s.showSubscriptionProgress,
              onChanged: (bool v) => unawaited(
                c.updateBooleanSetting('show_subscription_progress', v),
              ),
            ),
            _SettingSwitch(
              label: l.webMobileNav,
              value: s.mobileNav,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('mobile_nav', v)),
            ),
            _SettingSwitch(
              label: l.hideDisabled,
              value: s.hideDisabled,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('hide_disabled', v)),
            ),
            _SettingSwitch(
              label: l.disabledToBottom,
              value: s.disabledToBottom,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('disabled_to_bottom', v)),
            ),
            _SettingSwitch(
              label: l.weekStartsSunday,
              value: s.weekStartsSunday,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('week_starts_sunday', v)),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              isExpanded: true,
              initialValue:
                  <int>[3, 5, 10, 20].contains(s.upcomingPaymentsLimit)
                  ? s.upcomingPaymentsLimit
                  : 5,
              decoration: InputDecoration(labelText: l.dashboardUpcomingLimit),
              items: <DropdownMenuItem<int>>[
                DropdownMenuItem<int>(
                  value: 3,
                  child: Text(l.subscriptionsCountOption(3)),
                ),
                DropdownMenuItem<int>(
                  value: 5,
                  child: Text(l.subscriptionsCountOption(5)),
                ),
                DropdownMenuItem<int>(
                  value: 10,
                  child: Text(l.subscriptionsCountOption(10)),
                ),
                DropdownMenuItem<int>(
                  value: 20,
                  child: Text(l.subscriptionsCountOption(20)),
                ),
              ],
              onChanged: (int? val) {
                if (val != null) {
                  unawaited(c.updateUpcomingPaymentsLimit(val));
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.budgetSectionTitle,
          icon: Icons.account_balance_wallet_outlined,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _budgetCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l.monthlyBudgetFieldLabel(
                        c.mainCurrency?.code ?? l.mainCodeFallback,
                      ),
                      hintText: '0.00',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _periodBudgetCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l.periodBudget,
                      hintText: '0.00',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue:
                        <String>[
                          'monthly',
                          'fortnightly',
                          'weekly',
                          'semimonthly',
                        ].contains(_budgetPeriodType)
                        ? _budgetPeriodType
                        : 'monthly',
                    decoration: InputDecoration(labelText: l.periodTypeLabel),
                    items: <DropdownMenuItem<String>>[
                      DropdownMenuItem<String>(
                        value: 'monthly',
                        child: Text(l.periodMonthly),
                      ),
                      DropdownMenuItem<String>(
                        value: 'semimonthly',
                        child: Text(l.periodSemimonthly),
                      ),
                      DropdownMenuItem<String>(
                        value: 'fortnightly',
                        child: Text(l.periodFortnightly),
                      ),
                      DropdownMenuItem<String>(
                        value: 'weekly',
                        child: Text(l.periodWeekly),
                      ),
                    ],
                    onChanged: (String? val) {
                      if (val != null) setState(() => _budgetPeriodType = val);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _budgetAnchorDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null && mounted) {
                        setState(() => _budgetAnchorDate = picked);
                      }
                    },
                    icon: const Icon(Icons.date_range, size: 17),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _budgetAnchorDate != null
                            ? formatWallosDate(_budgetAnchorDate, lang: lang)
                            : l.startDateLabel,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_budgetPeriodType == 'semimonthly') ...<Widget>[
              const SizedBox(height: 10),
              TextField(
                controller: _secondPaydayCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.secondPaydayLabel),
              ),
            ],
            const SizedBox(height: 6),
            _SettingSwitch(
              label: l.useCustomPeriodLabel,
              value: _useCustomPeriod,
              onChanged: (bool v) => setState(() => _useCustomPeriod = v),
            ),
            const SizedBox(height: 6),
            FilledButton(
              onPressed: c.isMutating
                  ? null
                  : () async {
                      final m = double.tryParse(
                        _budgetCtrl.text.replaceAll(',', '.').trim(),
                      );
                      final p = double.tryParse(
                        _periodBudgetCtrl.text.replaceAll(',', '.').trim(),
                      );
                      final secDay = int.tryParse(
                        _secondPaydayCtrl.text.trim(),
                      );
                      await c.updateBudget(
                        monthlyBudget: m ?? 0,
                        periodBudget: p,
                        budgetPeriodType: _budgetPeriodType,
                        budgetPeriodAnchorDate: _budgetAnchorDate != null
                            ? formatYmd(_budgetAnchorDate!)
                            : null,
                        budgetPeriodSecondDay:
                            _budgetPeriodType == 'semimonthly'
                            ? (secDay ?? 15).clamp(1, 31)
                            : null,
                        useCustomPeriod: _useCustomPeriod,
                      );
                      _showSnack(l.budgetSaved);
                    },
              child: Text(l.saveBudgetButton),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.foldersSectionTitle(c.folders.length),
          icon: Icons.folder_outlined,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _folderCtrl,
                    decoration: InputDecoration(
                      labelText: l.newFolderLabel,
                      hintText: l.newFolderHint,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: c.isMutating
                      ? null
                      : () async {
                          final name = _folderCtrl.text.trim();
                          if (name.isEmpty) return;
                          _folderCtrl.clear();
                          await c.addFolder(name: name, color: _folderColor);
                        },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _folderPalette.map((String hex) {
                final selected = _folderColor == hex;
                return InkWell(
                  onTap: () => setState(() => _folderColor = hex),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: _parseHex(hex, w.main),
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: w.text, width: 2.2)
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            if (c.folders.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: c.folders
                    .map(
                      (WallosFolder f) => InputChip(
                        avatar: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: _parseHex(f.color, w.main),
                            shape: BoxShape.circle,
                          ),
                        ),
                        label: Text('${f.name} (${f.count})'),
                        onPressed: c.isMutating
                            ? null
                            : () => unawaited(_editFolderDialog(f)),
                        onDeleted: c.isMutating
                            ? null
                            : () => unawaited(c.deleteFolder(f.id)),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.paymentMethodsTitle(c.paymentMethods.length),
          icon: Icons.credit_card_outlined,
          children: <Widget>[
            TextField(
              controller: _paymentNameCtrl,
              decoration: InputDecoration(
                labelText: l.newPaymentMethodLabel,
                hintText: l.newPaymentMethodHint,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _paymentIconCtrl,
                    decoration: InputDecoration(
                      labelText: l.iconUrlOptionalLabel,
                      hintText: 'https://.../icon.png',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => unawaited(_pickIconForPaymentMethod()),
                  child: Text(l.searchIconButton),
                ),
                const SizedBox(width: 6),
                IconButton.filled(
                  onPressed: c.isMutating
                      ? null
                      : () async {
                          final name = _paymentNameCtrl.text.trim();
                          if (name.isEmpty) return;
                          final iconUrl = _paymentIconCtrl.text.trim();
                          _paymentNameCtrl.clear();
                          _paymentIconCtrl.clear();
                          await c.addPaymentMethod(
                            name: name,
                            iconUrl: iconUrl,
                          );
                        },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            if (c.paymentMethods.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              ...c.paymentMethods.map(
                (WallosPaymentMethod pm) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: SubscriptionLogo(
                    name: pm.name,
                    logoUrl: resolveWallosAssetUrl(baseUrl, pm.icon),
                    size: 32,
                  ),
                  title: Text(pm.name),
                  onTap: c.isMutating
                      ? null
                      : () => unawaited(_editPaymentMethodDialog(pm)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Switch.adaptive(
                        value: pm.enabled,
                        onChanged: c.isMutating
                            ? null
                            : (bool v) => unawaited(
                                c.togglePaymentMethod(id: pm.id, enabled: v),
                              ),
                      ),
                      if (!pm.inUse)
                        IconButton(
                          tooltip: l.deleteButton,
                          onPressed: c.isMutating
                              ? null
                              : () => unawaited(c.deletePaymentMethod(pm.id)),
                          icon: Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: w.error,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.currenciesSectionTitle(c.currencies.length),
          icon: Icons.currency_exchange_outlined,
          children: <Widget>[
            DropdownButtonFormField<int>(
              isExpanded: true,
              initialValue: _fixerProvider,
              decoration: InputDecoration(labelText: l.fixerProviderLabel),
              items: <DropdownMenuItem<int>>[
                const DropdownMenuItem<int>(value: 0, child: Text('Fixer.io')),
                const DropdownMenuItem<int>(
                  value: 1,
                  child: Text('APILayer.com'),
                ),
                DropdownMenuItem<int>(value: 2, child: Text(l.frankfurterFree)),
                DropdownMenuItem<int>(
                  value: 3,
                  child: Text(l.allRatesTodayFree),
                ),
              ],
              onChanged: (int? val) {
                if (val != null) setState(() => _fixerProvider = val);
              },
            ),
            if (_fixerProvider == 0 || _fixerProvider == 1) ...<Widget>[
              const SizedBox(height: 8),
              TextField(
                controller: _fixerKeyCtrl,
                decoration: InputDecoration(
                  labelText: l.fixerApiKeyLabel,
                  hintText: c.fixerConfig?.hasApiKey == true
                      ? l.fixerApiKeySavedHint
                      : l.enterApiKeyHint,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: c.isMutating
                      ? null
                      : () async {
                          try {
                            final msg = await c.updateExchangeRates();
                            _showSnack(
                              msg.isNotEmpty ? msg : l.ratesUpdatedMsg,
                            );
                          } catch (e) {
                            _showSnack(
                              WallosApiClient.sanitizeErrorMessage(
                                e,
                                lang: c.languageCode,
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.sync, size: 16),
                  label: Text(l.updateRatesNowButton),
                ),
                OutlinedButton(
                  onPressed: c.isMutating
                      ? null
                      : () async {
                          await c.saveFixer(
                            provider: _fixerProvider,
                            apiKey: _fixerKeyCtrl.text,
                          );
                          _showSnack(l.providerSaved);
                        },
                  child: Text(l.saveProvider),
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: <Widget>[
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _curNameCtrl,
                    decoration: InputDecoration(labelText: l.currencyNameLabel),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: _curCodeCtrl,
                    decoration: InputDecoration(labelText: l.currencyCodeLabel),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: _curSymbolCtrl,
                    decoration: InputDecoration(
                      labelText: l.currencySymbolLabel,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _curRateCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: l.currencyRateLabel),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: c.isMutating
                      ? null
                      : () async {
                          final name = _curNameCtrl.text.trim();
                          final code = _curCodeCtrl.text.trim();
                          final sym = _curSymbolCtrl.text.trim();
                          if (name.isEmpty || code.isEmpty || sym.isEmpty) {
                            return;
                          }
                          final rate =
                              double.tryParse(
                                _curRateCtrl.text.replaceAll(',', '.').trim(),
                              ) ??
                              1.0;
                          _curNameCtrl.clear();
                          _curCodeCtrl.clear();
                          _curSymbolCtrl.clear();
                          _curRateCtrl.text = '1.0';
                          await c.addCurrency(
                            name: name,
                            symbol: sym,
                            code: code,
                            rate: rate,
                          );
                        },
                  icon: const Icon(Icons.add, size: 17),
                  label: Text(l.addCurrencyButton),
                ),
              ],
            ),
            if (c.currencies.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: c.currencies
                    .map(
                      (WallosCurrency cur) => InputChip(
                        label: Text(
                          '${cur.code} (${cur.symbol}) • ${cur.rate}',
                        ),
                        onPressed: c.isMutating
                            ? null
                            : () => unawaited(_editCurrencyDialog(cur)),
                        onDeleted:
                            cur.inUse ||
                                cur.id == c.mainCurrencyId ||
                                c.isMutating
                            ? null
                            : () => unawaited(c.deleteCurrency(cur.id)),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.categoriesTitle(c.categories.length),
          icon: Icons.category_outlined,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _categoryCtrl,
                    decoration: InputDecoration(
                      labelText: l.newCategoryLabel,
                      hintText: l.newCategoryHint,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: c.isMutating
                      ? null
                      : () async {
                          final name = _categoryCtrl.text.trim();
                          if (name.isEmpty) return;
                          _categoryCtrl.clear();
                          await c.addCategory(name);
                        },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            if (c.categories.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: c.categories
                    .map(
                      (WallosCategory cat) => InputChip(
                        label: Text(cat.name),
                        onPressed: c.isMutating
                            ? null
                            : () => unawaited(_editCategoryDialog(cat)),
                        onDeleted: cat.inUse || c.isMutating
                            ? null
                            : () => unawaited(c.deleteCategory(cat.id)),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.householdTitle(c.household.length),
          icon: Icons.group_outlined,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _memberNameCtrl,
                    decoration: InputDecoration(
                      labelText: l.memberNameLabel,
                      hintText: l.memberNameHint,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _memberEmailCtrl,
                    decoration: InputDecoration(
                      labelText: l.emailOptionalLabel,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: c.isMutating
                      ? null
                      : () async {
                          final name = _memberNameCtrl.text.trim();
                          if (name.isEmpty) return;
                          final email = _memberEmailCtrl.text.trim();
                          _memberNameCtrl.clear();
                          _memberEmailCtrl.clear();
                          await c.addHouseholdMember(name, email: email);
                        },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            if (c.household.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: c.household
                    .map(
                      (WallosHouseholdMember member) => InputChip(
                        label: Text(member.name),
                        onPressed: c.isMutating
                            ? null
                            : () => unawaited(_editMemberDialog(member)),
                        onDeleted: member.inUse || c.isMutating
                            ? null
                            : () =>
                                  unawaited(c.deleteHouseholdMember(member.id)),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.notificationsWebTitle,
          icon: Icons.notifications_active_outlined,
          children: <Widget>[
            if (c.notificationSummary != null) ...<Widget>[
              Text(
                l.notificationReminderSummary(c.notificationSummary!.days),
                style: TextStyle(color: w.text, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(
                c.notificationSummary!.enabledChannels.isEmpty
                    ? l.noActiveNotificationChannels
                    : l.activeNotificationChannels(
                        c.notificationSummary!.enabledChannels
                            .map(l.notificationChannelName)
                            .join(', '),
                      ),
                style: TextStyle(color: w.textMuted, fontSize: 12),
              ),
            ] else
              Text(
                l.webSettingsFallbackNote,
                style: TextStyle(color: w.textMuted, fontSize: 12),
              ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.icon(
                  onPressed: () => unawaited(
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            NotificationsSettingsScreen(controller: c),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.tune, size: 17),
                  label: Text(l.manageNotificationsButton),
                ),
                OutlinedButton.icon(
                  onPressed: () => unawaited(_openWebPath('/settings.php')),
                  icon: const Icon(Icons.open_in_new, size: 17),
                  label: Text(l.openWebSettings),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: l.serverConnectionTitle,
          icon: Icons.cloud_done_outlined,
          children: <Widget>[
            Text(
              l.serverLabel(c.serverConfig?.baseUrl ?? '-'),
              style: TextStyle(color: w.text, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              l.appVersionLabel(AppStrings.appVersion),
              style: TextStyle(color: w.textMuted, fontSize: 12),
            ),
            if (c.serverVersion.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                l.wallosVersionLabel(c.serverVersion),
                style: TextStyle(color: w.textMuted, fontSize: 12),
              ),
            ],
            if (c.user != null && c.user!.email.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                l.accountLabel(c.user!.username, c.user!.email),
                style: TextStyle(color: w.textMuted, fontSize: 12),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: c.isRefreshing
                        ? null
                        : () => unawaited(c.refreshAll()),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(l.refresh),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: w.error,
                      side: BorderSide(color: w.error.withValues(alpha: 0.4)),
                    ),
                    onPressed: () => unawaited(c.disconnect()),
                    icon: const Icon(Icons.logout, size: 18),
                    label: Text(l.disconnectButton),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 19, color: w.main),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: w.text,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontSize: 14)),
      value: value,
      onChanged: onChanged,
    );
  }
}
