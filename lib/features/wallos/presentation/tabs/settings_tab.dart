import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/utils/format_utils.dart';
import 'package:wallos_mobile/features/wallos/data/icon_search_service.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';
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
  String _budgetPeriodType = 'monthly';
  DateTime? _budgetAnchorDate;

  final _mainColorCtrl = TextEditingController(text: '#2563EB');
  final _accentColorCtrl = TextEditingController(text: '#93C5FD');
  final _hoverColorCtrl = TextEditingController(text: '#1D4ED8');
  final _customCssCtrl = TextEditingController();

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
  String? _syncedCustomCss;
  int? _syncedFixerProvider;
  int? _syncedMaxUsers;
  bool _syncedCustomColors = false;

  @override
  void dispose() {
    _budgetCtrl.dispose();
    _periodBudgetCtrl.dispose();
    _mainColorCtrl.dispose();
    _accentColorCtrl.dispose();
    _hoverColorCtrl.dispose();
    _customCssCtrl.dispose();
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
    final pb = c.periodBudget?.periodBudget;
    if (pb != null && pb != _syncedPeriodBudget) {
      _syncedPeriodBudget = pb;
      _periodBudgetCtrl.text = pb > 0 ? pb.toStringAsFixed(2) : '';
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

  Future<void> _pickIconForPaymentMethod() async {
    final url = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => IconSearchSheet(
        service: widget.controller.iconSearchService,
        initialQuery: _paymentNameCtrl.text.trim(),
        initialSource: widget.controller.preferredIconSource,
      ),
    );
    if (url != null && url.isNotEmpty && mounted) {
      setState(() => _paymentIconCtrl.text = url);
    }
  }

  Future<void> _openWebSettings() async {
    final base = widget.controller.serverConfig?.baseUrl ?? '';
    final uri = Uri.tryParse('$base/settings.php');
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncFromController();
    final w = context.wallos;
    final c = widget.controller;
    final s = c.settings;
    final baseUrl = c.serverConfig?.baseUrl ?? '';

    const accentChoices = <(String, String, Color)>[
      ('blue', 'Mavi', Color(0xFF2563EB)),
      ('green', 'Yeşil', Color(0xFF6B8E23)),
      ('purple', 'Mor', Color(0xFF6D4AFF)),
      ('red', 'Kırmızı', Color(0xFFF45A40)),
      ('yellow', 'Sarı', Color(0xFFFFAE00)),
      ('custom', 'Özel', Color(0xFF64748B)),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: <Widget>[
        _SettingsSectionCard(
          title: 'Görünüm ve Tema',
          icon: Icons.palette_outlined,
          children: <Widget>[
            Text(
              'Tema Modu',
              style: TextStyle(
                color: w.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.system,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Sistem'),
                  ),
                  icon: Icon(Icons.brightness_auto_outlined, size: 16),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: FittedBox(fit: BoxFit.scaleDown, child: Text('Açık')),
                  icon: Icon(Icons.light_mode_outlined, size: 16),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: FittedBox(fit: BoxFit.scaleDown, child: Text('Koyu')),
                  icon: Icon(Icons.dark_mode_outlined, size: 16),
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
              'Wallos Vurgu Rengi',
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
                      decoration: const InputDecoration(labelText: 'Ana Renk'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _accentColorCtrl,
                      decoration: const InputDecoration(labelText: 'Vurgu'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _hoverColorCtrl,
                      decoration: const InputDecoration(labelText: 'Hover'),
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
                  _showSnack('Özel renkler kaydedildi');
                },
                child: const Text('Özel Renkleri Kaydet'),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _customCssCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Özel CSS (Web Arayüzü)',
                hintText: 'body { ... }',
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: () async {
                  await c.updateCustomCss(_customCssCtrl.text);
                  _showSnack('Özel CSS kaydedildi');
                },
                child: const Text('CSS Kaydet'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: 'İkon ve Logo Ayarları',
          icon: Icons.image_search_outlined,
          children: <Widget>[
            _SettingSwitch(
              label: 'Logoların Arka Planını Kaldır',
              value: s.removeBackground,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('remove_background', v)),
            ),
            _SettingSwitch(
              label: 'Kare Logo Çerçevesi',
              value: s.squareIcons,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('square_icons', v)),
            ),
            const SizedBox(height: 10),
            Text(
              'Varsayılan İkon Arama Kaynağı',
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
                  label: const Text('Tümü'),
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
                        initialSource: c.preferredIconSource,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.search, size: 17),
                  label: const Text('İkon Bulucuyu Aç'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    c.iconSearchService.clearCache();
                    _showSnack('İkon önbelleği temizlendi');
                  },
                  icon: const Icon(Icons.cleaning_services_outlined, size: 17),
                  label: const Text('Önbelleği Temizle'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: 'Gösterim Ayarları',
          icon: Icons.tune_outlined,
          children: <Widget>[
            _SettingSwitch(
              label: 'Aylık Eşdeğer Fiyatı Göster',
              value: s.monthlyPrice,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('monthly_price', v)),
            ),
            _SettingSwitch(
              label: 'Ana Para Birimine Çevir',
              value: s.convertCurrency,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('convert_currency', v)),
            ),
            _SettingSwitch(
              label: 'Orijinal Fiyatı Parantezde Göster',
              value: s.showOriginalPrice,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('show_original_price', v)),
            ),
            _SettingSwitch(
              label: 'Döngü İlerleme Çubuğu',
              value: s.showSubscriptionProgress,
              onChanged: (bool v) => unawaited(
                c.updateBooleanSetting('show_subscription_progress', v),
              ),
            ),
            _SettingSwitch(
              label: 'Web Mobil Navigasyon (Mobile Nav)',
              value: s.mobileNav,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('mobile_nav', v)),
            ),
            _SettingSwitch(
              label: 'Pasifleri Gizle',
              value: s.hideDisabled,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('hide_disabled', v)),
            ),
            _SettingSwitch(
              label: 'Pasifleri En Alta Al',
              value: s.disabledToBottom,
              onChanged: (bool v) =>
                  unawaited(c.updateBooleanSetting('disabled_to_bottom', v)),
            ),
            _SettingSwitch(
              label: 'Takvim Haftası Pazar Başlasın',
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
              decoration: const InputDecoration(
                labelText: 'Panel Yaklaşan Ödeme Limiti',
              ),
              items: const <DropdownMenuItem<int>>[
                DropdownMenuItem<int>(value: 3, child: Text('3 Abonelik')),
                DropdownMenuItem<int>(value: 5, child: Text('5 Abonelik')),
                DropdownMenuItem<int>(value: 10, child: Text('10 Abonelik')),
                DropdownMenuItem<int>(value: 20, child: Text('20 Abonelik')),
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
          title: 'Aylık ve Dönem Bütçesi',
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
                      labelText:
                          'Aylık Bütçe (${c.mainCurrency?.code ?? 'Ana'})',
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
                    decoration: const InputDecoration(
                      labelText: 'Dönem Bütçesi',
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
                    initialValue: _budgetPeriodType,
                    decoration: const InputDecoration(labelText: 'Dönem Tipi'),
                    items: const <DropdownMenuItem<String>>[
                      DropdownMenuItem<String>(
                        value: 'monthly',
                        child: Text('Aylık'),
                      ),
                      DropdownMenuItem<String>(
                        value: 'fortnightly',
                        child: Text('İki Haftalık'),
                      ),
                      DropdownMenuItem<String>(
                        value: 'weekly',
                        child: Text('Haftalık'),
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
                            ? formatWallosDate(_budgetAnchorDate)
                            : 'Başlangıç Tarihi',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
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
                      await c.updateBudget(
                        monthlyBudget: m ?? 0,
                        periodBudget: p,
                        budgetPeriodType: _budgetPeriodType,
                        budgetPeriodAnchorDate: _budgetAnchorDate != null
                            ? formatYmd(_budgetAnchorDate!)
                            : null,
                      );
                      _showSnack('Bütçe ayarları kaydedildi');
                    },
              child: const Text('Bütçe Ayarlarını Kaydet'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: 'Ödeme Yöntemleri (${c.paymentMethods.length})',
          icon: Icons.credit_card_outlined,
          children: <Widget>[
            TextField(
              controller: _paymentNameCtrl,
              decoration: const InputDecoration(
                labelText: 'Yeni Ödeme Yöntemi Adı',
                hintText: 'Örn. Banka Kartı',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _paymentIconCtrl,
                    decoration: const InputDecoration(
                      labelText: 'İkon URL (İsteğe Bağlı)',
                      hintText: 'https://.../icon.png',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => unawaited(_pickIconForPaymentMethod()),
                  child: const Text('İkon Ara'),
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
                          tooltip: 'Sil',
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
          title: 'Para Birimleri & Döviz Kuru (${c.currencies.length})',
          icon: Icons.currency_exchange_outlined,
          children: <Widget>[
            DropdownButtonFormField<int>(
              isExpanded: true,
              initialValue: _fixerProvider,
              decoration: const InputDecoration(
                labelText: 'Döviz Kuru Sağlayıcısı',
              ),
              items: const <DropdownMenuItem<int>>[
                DropdownMenuItem<int>(value: 0, child: Text('Fixer.io')),
                DropdownMenuItem<int>(value: 1, child: Text('APILayer.com')),
                DropdownMenuItem<int>(
                  value: 2,
                  child: Text('Frankfurter (Ücretsiz)'),
                ),
                DropdownMenuItem<int>(
                  value: 3,
                  child: Text('AllRatesToday (Ücretsiz)'),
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
                  labelText: 'Fixer / APILayer API Anahtarı',
                  hintText: c.fixerConfig?.hasApiKey == true
                      ? '•••••••• (Kayıtlı anahtarı değiştirmek için yazın)'
                      : 'API anahtarını girin',
                ),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: c.isMutating
                    ? null
                    : () async {
                        await c.saveFixer(
                          provider: _fixerProvider,
                          apiKey: _fixerKeyCtrl.text,
                        );
                        _showSnack('Döviz sağlayıcısı kaydedildi');
                      },
                child: const Text('Sağlayıcıyı Kaydet'),
              ),
            ),
            const Divider(height: 22),
            Row(
              children: <Widget>[
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _curNameCtrl,
                    decoration: const InputDecoration(labelText: 'Para Birimi'),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: _curCodeCtrl,
                    decoration: const InputDecoration(labelText: 'Kod'),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: _curSymbolCtrl,
                    decoration: const InputDecoration(labelText: 'Sembol'),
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
                    decoration: const InputDecoration(labelText: 'Kur'),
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
                  label: const Text('Birim Ekle'),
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
          title: 'Kategoriler (${c.categories.length})',
          icon: Icons.category_outlined,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _categoryCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Yeni Kategori',
                      hintText: 'Örn. Bulut',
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
          title: 'Hane Üyeleri (${c.household.length})',
          icon: Icons.group_outlined,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _memberNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Üye Adı',
                      hintText: 'Ad Soyad',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _memberEmailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'E-posta (Opsiyonel)',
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
          title: 'Bildirimler ve Web Ayarları',
          icon: Icons.notifications_active_outlined,
          children: <Widget>[
            if (c.notificationSummary != null) ...<Widget>[
              Text(
                'Hatırlatma: Ödemeden ${c.notificationSummary!.days} gün önce',
                style: TextStyle(color: w.text, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(
                c.notificationSummary!.enabledChannels.isEmpty
                    ? 'Aktif bildirim kanalı yok'
                    : 'Aktif Kanallar: ${c.notificationSummary!.enabledChannels.join(', ')}',
                style: TextStyle(color: w.textMuted, fontSize: 12),
              ),
            ] else
              Text(
                'Sunucu bildirim kanalları (Discord, Telegram, E-posta, ntfy, Pushover, Webhook), AI Önerileri ve SerpAPI ayarları için Web panelini kullanabilirsin.',
                style: TextStyle(color: w.textMuted, fontSize: 12),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => unawaited(_openWebSettings()),
              icon: const Icon(Icons.open_in_new, size: 17),
              label: const Text('Wallos Web Ayarlarını Aç'),
            ),
          ],
        ),
        if (c.adminSettings != null) ...<Widget>[
          const SizedBox(height: 14),
          _SettingsSectionCard(
            title: 'Yönetici (Admin) Ayarları',
            icon: Icons.admin_panel_settings_outlined,
            children: <Widget>[
              _SettingSwitch(
                label: 'Yeni Kullanıcı Kayıtlarına İzin Ver',
                value: c.adminSettings!.registrationsOpen,
                onChanged: (bool v) => unawaited(
                  c.updateAdminSetting('registrations_open', v ? '1' : '0'),
                ),
              ),
              _SettingSwitch(
                label: 'E-posta Doğrulaması Zorunlu',
                value: c.adminSettings!.requireEmailVerification,
                onChanged: (bool v) => unawaited(
                  c.updateAdminSetting(
                    'require_email_verification',
                    v ? '1' : '0',
                  ),
                ),
              ),
              _SettingSwitch(
                label: 'Sürüm Güncelleme Bildirimleri',
                value: c.adminSettings!.updateNotification,
                onChanged: (bool v) => unawaited(
                  c.updateAdminSetting('update_notification', v ? '1' : '0'),
                ),
              ),
              _SettingSwitch(
                label: 'Şifreli Girişi Devre Dışı Bırak',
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
                      decoration: const InputDecoration(
                        labelText: 'Maksimum Kullanıcı Sayısı',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: c.isMutating
                        ? null
                        : () async {
                            final maxU =
                                int.tryParse(_maxUsersCtrl.text.trim()) ?? 100;
                            await c.updateAdminSetting(
                              'max_users',
                              maxU.toString(),
                            );
                            _showSnack('Yönetici ayarı kaydedildi');
                          },
                    child: const Text('Kaydet'),
                  ),
                ],
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        _SettingsSectionCard(
          title: 'Sunucu Bağlantısı',
          icon: Icons.cloud_done_outlined,
          children: <Widget>[
            Text(
              'Sunucu: ${c.serverConfig?.baseUrl ?? '-'}',
              style: TextStyle(color: w.text, fontSize: 13),
            ),
            if (c.serverVersion.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                'Wallos Sürümü: ${c.serverVersion}',
                style: TextStyle(color: w.textMuted, fontSize: 12),
              ),
            ],
            if (c.user != null && c.user!.email.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                'Hesap: ${c.user!.username} (${c.user!.email})',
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
                    label: const Text('Yenile'),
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
                    label: const Text('Bağlantıyı Kes'),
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
