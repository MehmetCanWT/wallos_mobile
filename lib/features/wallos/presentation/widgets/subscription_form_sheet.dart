import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/utils/format_utils.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_api_client.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/icon_search_sheet.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_logo.dart';

class SubscriptionFormSheet extends StatefulWidget {
  const SubscriptionFormSheet({
    required this.controller,
    this.existing,
    super.key,
  });

  final WallosController controller;
  final WallosSubscription? existing;

  @override
  State<SubscriptionFormSheet> createState() => _SubscriptionFormSheetState();
}

class _SubscriptionFormSheetState extends State<SubscriptionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _freqCtrl;
  late final TextEditingController _urlCtrl;
  late final TextEditingController _logoUrlCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _notifyDaysCtrl;

  late int _currencyId;
  late int _cycle;
  late DateTime _nextPayment;
  DateTime? _startDate;
  DateTime? _cancellationDate;
  late bool _autoFillNextDate;
  late bool _autoRenew;
  late bool _inactive;
  late bool _notify;
  int? _categoryId;
  int? _paymentMethodId;
  int? _payerUserId;
  String? _submitError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    final c = widget.controller;
    _nameCtrl = TextEditingController(text: ex?.name ?? '');
    _priceCtrl = TextEditingController(
      text: ex != null ? ex.price.toStringAsFixed(2) : '',
    );
    _freqCtrl = TextEditingController(text: (ex?.frequency ?? 1).toString());
    _urlCtrl = TextEditingController(text: ex?.url ?? '');
    _logoUrlCtrl = TextEditingController();
    _notesCtrl = TextEditingController(text: ex?.notes ?? '');
    _notifyDaysCtrl = TextEditingController(
      text: (ex?.notifyDaysBefore ?? 1).toString(),
    );

    _currencyId = ex?.currencyId ?? c.mainCurrencyId;
    _cycle = ex?.cycle ?? 3;
    _startDate = ex?.startDate ?? DateTime.now();
    _cancellationDate = ex?.cancellationDate;
    _autoFillNextDate = ex == null;
    _nextPayment =
        ex?.nextPayment ??
        computeNextPaymentDate(
          startDate: _startDate!,
          cycle: _cycle,
          frequency: 1,
        );
    _autoRenew = ex?.autoRenew ?? true;
    _inactive = ex?.inactive ?? false;
    _notify = ex?.notify ?? false;
    _categoryId = (ex?.categoryId ?? 0) > 0
        ? ex!.categoryId
        : (c.categories.isNotEmpty ? c.categories.first.id : null);
    _paymentMethodId = (ex?.paymentMethodId ?? 0) > 0
        ? ex!.paymentMethodId
        : (c.paymentMethods.isNotEmpty ? c.paymentMethods.first.id : null);
    _payerUserId = (ex?.payerUserId ?? 0) > 0
        ? ex!.payerUserId
        : (c.household.isNotEmpty ? c.household.first.id : null);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _freqCtrl.dispose();
    _urlCtrl.dispose();
    _logoUrlCtrl.dispose();
    _notesCtrl.dispose();
    _notifyDaysCtrl.dispose();
    super.dispose();
  }

  void _recalculateNextPayment() {
    final anchor = _startDate ?? DateTime.now();
    final freq = (int.tryParse(_freqCtrl.text.trim()) ?? 1).clamp(1, 365);
    _nextPayment = computeNextPaymentDate(
      startDate: anchor,
      cycle: _cycle,
      frequency: freq,
    );
  }

  Future<void> _pickDate({required String target}) async {
    final initial = switch (target) {
      'next' => _nextPayment,
      'cancel' => _cancellationDate ?? DateTime.now(),
      _ => _startDate ?? DateTime.now(),
    };
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2015),
      lastDate: DateTime(2040),
    );
    if (picked == null) return;
    setState(() {
      if (target == 'next') {
        _nextPayment = picked;
        _autoFillNextDate = false;
      } else if (target == 'cancel') {
        _cancellationDate = picked;
      } else {
        _startDate = picked;
        if (_autoFillNextDate) {
          _recalculateNextPayment();
        }
      }
    });
  }

  Future<void> _openIconPicker() async {
    final nameQuery = _nameCtrl.text.trim();
    final urlHost = Uri.tryParse(_urlCtrl.text.trim())?.host ?? '';
    final initialQuery = nameQuery.isNotEmpty ? nameQuery : urlHost;
    final pickedUrl = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => IconSearchSheet(
        service: widget.controller.iconSearchService,
        initialQuery: initialQuery,
        initialSource: widget.controller.preferredIconSource,
      ),
    );
    if (pickedUrl != null && pickedUrl.isNotEmpty && mounted) {
      setState(() => _logoUrlCtrl.text = pickedUrl);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _submitError = null;
    });
    try {
      final price = double.parse(_priceCtrl.text.replaceAll(',', '.').trim());
      final freq = (int.tryParse(_freqCtrl.text.trim()) ?? 1).clamp(1, 365);
      final notifyDays = (int.tryParse(_notifyDaysCtrl.text.trim()) ?? 1).clamp(
        0,
        60,
      );
      final draft = WallosSubscriptionDraft(
        name: _nameCtrl.text,
        price: price,
        currencyId: _currencyId,
        cycle: _cycle,
        frequency: freq,
        nextPayment: formatYmd(_nextPayment),
        startDate: _startDate != null ? formatYmd(_startDate!) : null,
        cancellationDate: _cancellationDate != null
            ? formatYmd(_cancellationDate!)
            : null,
        autoRenew: _cycle == 5 ? false : _autoRenew,
        paymentMethodId: _paymentMethodId,
        payerUserId: _payerUserId,
        categoryId: _categoryId,
        notes: _notesCtrl.text,
        url: _urlCtrl.text,
        notify: _notify,
        notifyDaysBefore: notifyDays,
        inactive: _inactive,
        logoUrl: _logoUrlCtrl.text,
      );

      if (widget.existing == null) {
        await widget.controller.addSubscription(draft);
      } else {
        await widget.controller.editSubscription(widget.existing!.id, draft);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(
          () => _submitError = WallosApiClient.sanitizeErrorMessage(
            e,
            lang: widget.controller.languageCode,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final c = widget.controller;
    final lang = c.languageCode;
    final isEdit = widget.existing != null;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 8,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    isEdit ? l.editSubscriptionTitle : l.addSubscriptionTitle,
                    style: TextStyle(
                      color: w.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_submitError != null) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: w.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _submitError!,
                        style: TextStyle(color: w.error, fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: l.subscriptionNameLabel,
                      hintText: l.subscriptionNameHint,
                    ),
                    validator: (String? v) =>
                        (v == null || v.trim().isEmpty) ? l.nameRequired : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _priceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l.priceLabel,
                            hintText: '99.90',
                          ),
                          validator: (String? v) {
                            final parsed = double.tryParse(
                              v?.replaceAll(',', '.').trim() ?? '',
                            );
                            if (parsed == null || parsed < 0) {
                              return l.validAmountRequired;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<int>(
                          isExpanded: true,
                          initialValue:
                              c.currencies.any(
                                (WallosCurrency item) => item.id == _currencyId,
                              )
                              ? _currencyId
                              : null,
                          decoration: InputDecoration(
                            labelText: l.currencyShortLabel,
                          ),
                          items: c.currencies
                              .map(
                                (WallosCurrency cur) => DropdownMenuItem<int>(
                                  value: cur.id,
                                  child: Text('${cur.code} (${cur.symbol})'),
                                ),
                              )
                              .toList(),
                          onChanged: (int? val) {
                            if (val != null) setState(() => _currencyId = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<int>(
                          isExpanded: true,
                          initialValue: _cycle,
                          decoration: InputDecoration(
                            labelText: l.billingCycleFieldLabel,
                          ),
                          items: <DropdownMenuItem<int>>[
                            DropdownMenuItem<int>(
                              value: 1,
                              child: Text(l.cycleDay),
                            ),
                            DropdownMenuItem<int>(
                              value: 2,
                              child: Text(l.cycleWeek),
                            ),
                            DropdownMenuItem<int>(
                              value: 3,
                              child: Text(l.cycleMonth),
                            ),
                            DropdownMenuItem<int>(
                              value: 4,
                              child: Text(l.cycleYear),
                            ),
                            DropdownMenuItem<int>(
                              value: 5,
                              child: Text(l.cycleOneTime),
                            ),
                          ],
                          onChanged: (int? val) {
                            if (val != null) {
                              setState(() {
                                _cycle = val;
                                if (_cycle == 5) _autoRenew = false;
                                if (_autoFillNextDate) {
                                  _recalculateNextPayment();
                                }
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _freqCtrl,
                          enabled: _cycle != 5,
                          keyboardType: TextInputType.number,
                          onChanged: (_) {
                            if (_autoFillNextDate) {
                              setState(_recalculateNextPayment);
                            }
                          },
                          decoration: InputDecoration(
                            labelText: l.frequencyLabel,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(target: 'start'),
                          icon: const Icon(Icons.calendar_today, size: 17),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l.startDateButton(
                                formatWallosDate(_startDate, lang: lang),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(target: 'next'),
                          icon: const Icon(Icons.event, size: 17),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l.nextDateButton(
                                formatWallosDate(_nextPayment, lang: lang),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile.adaptive(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l.autoDetermineNextDate,
                      style: const TextStyle(fontSize: 13),
                    ),
                    value: _autoFillNextDate,
                    onChanged: _cycle == 5
                        ? null
                        : (bool v) {
                            setState(() {
                              _autoFillNextDate = v;
                              if (v) _recalculateNextPayment();
                            });
                          },
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _cycle == 5
                          ? null
                          : () => setState(_recalculateNextPayment),
                      icon: const Icon(Icons.auto_fix_high_outlined, size: 16),
                      label: Text(l.autoCalculateButton),
                    ),
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(target: 'cancel'),
                          icon: const Icon(Icons.event_busy_outlined, size: 17),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _cancellationDate != null
                                  ? l.cancellationDateButton(
                                      formatWallosDate(
                                        _cancellationDate,
                                        lang: lang,
                                      ),
                                    )
                                  : l.pickCancellationOptional,
                            ),
                          ),
                        ),
                      ),
                      if (_cancellationDate != null) ...<Widget>[
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: l.clearCancellationTooltip,
                          onPressed: () =>
                              setState(() => _cancellationDate = null),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ],
                  ),
                  if (c.categories.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      isExpanded: true,
                      initialValue:
                          c.categories.any(
                            (WallosCategory item) => item.id == _categoryId,
                          )
                          ? _categoryId
                          : null,
                      decoration: InputDecoration(labelText: l.categoryLabel),
                      items: c.categories
                          .map(
                            (WallosCategory cat) => DropdownMenuItem<int>(
                              value: cat.id,
                              child: Text(cat.name),
                            ),
                          )
                          .toList(),
                      onChanged: (int? val) =>
                          setState(() => _categoryId = val),
                    ),
                  ],
                  if (c.paymentMethods.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      isExpanded: true,
                      initialValue:
                          c.paymentMethods.any(
                            (WallosPaymentMethod item) =>
                                item.id == _paymentMethodId,
                          )
                          ? _paymentMethodId
                          : null,
                      decoration: InputDecoration(
                        labelText: l.paymentMethodLabel,
                      ),
                      items: c.paymentMethods
                          .map(
                            (WallosPaymentMethod pm) => DropdownMenuItem<int>(
                              value: pm.id,
                              child: Text(pm.name),
                            ),
                          )
                          .toList(),
                      onChanged: (int? val) =>
                          setState(() => _paymentMethodId = val),
                    ),
                  ],
                  if (c.household.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      isExpanded: true,
                      initialValue:
                          c.household.any(
                            (WallosHouseholdMember item) =>
                                item.id == _payerUserId,
                          )
                          ? _payerUserId
                          : null,
                      decoration: InputDecoration(labelText: l.payerLabel),
                      items: c.household
                          .map(
                            (WallosHouseholdMember m) => DropdownMenuItem<int>(
                              value: m.id,
                              child: Text(m.name),
                            ),
                          )
                          .toList(),
                      onChanged: (int? val) =>
                          setState(() => _payerUserId = val),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _urlCtrl,
                    decoration: InputDecoration(
                      labelText: l.webAddressLabel,
                      hintText: 'https://...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      SubscriptionLogo(
                        name: _nameCtrl.text.trim().isEmpty
                            ? 'W'
                            : _nameCtrl.text.trim(),
                        logoUrl: _logoUrlCtrl.text.trim().isNotEmpty
                            ? _logoUrlCtrl.text.trim()
                            : widget.existing?.resolvedLogoUrl(
                                c.serverConfig?.baseUrl ?? '',
                              ),
                        size: 46,
                        square: c.settings.squareIcons,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _logoUrlCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: l.logoUrlOptionalLabel,
                            hintText: 'https://.../logo.png',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => unawaited(_openIconPicker()),
                        icon: const Icon(Icons.image_search_outlined, size: 18),
                        label: Text(l.searchIconButton),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: l.notesLabel),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.autoRenewLabel),
                    value: _cycle == 5 ? false : _autoRenew,
                    onChanged: _cycle == 5
                        ? null
                        : (bool v) => setState(() => _autoRenew = v),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.inactiveDisabledSwitch),
                    value: _inactive,
                    onChanged: (bool v) => setState(() => _inactive = v),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.paymentNotificationSwitch),
                    value: _notify,
                    onChanged: (bool v) => setState(() => _notify = v),
                  ),
                  if (_notify) ...<Widget>[
                    TextFormField(
                      controller: _notifyDaysCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l.notifyDaysBeforeLabel,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: Text(
                      _saving
                          ? l.savingButton
                          : (isEdit ? l.updateButton : l.addButton),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
