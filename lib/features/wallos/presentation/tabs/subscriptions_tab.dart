import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/utils/format_utils.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_card.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_detail_sheet.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_form_sheet.dart';

class SubscriptionsTab extends StatefulWidget {
  const SubscriptionsTab({required this.controller, super.key});

  final WallosController controller;

  @override
  State<SubscriptionsTab> createState() => _SubscriptionsTabState();
}

class _SubscriptionsTabState extends State<SubscriptionsTab> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _parseColor(String raw, Color fallback) {
    final clean = raw.trim().replaceFirst('#', '');
    if (clean.length == 6) {
      final v = int.tryParse('FF$clean', radix: 16);
      if (v != null) return Color(v);
    }
    return fallback;
  }

  void _openFilterSheet() {
    final c = widget.controller;
    var tempState = c.filterState;
    var tempCategory = c.filterCategoryId;
    var tempPayment = c.filterPaymentMethodId;
    var tempMember = c.filterMemberId;
    var tempFolder = c.filterFolderId;

    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (BuildContext sheetContext) {
          final w = sheetContext.wallos;
          final l = sheetContext.l10n;
          return StatefulBuilder(
            builder: (BuildContext ctx, StateSetter setSheetState) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          l.filterSubscriptions,
                          style: TextStyle(
                            color: w.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<int?>(
                          isExpanded: true,
                          initialValue: tempState,
                          decoration: InputDecoration(labelText: l.stateLabel),
                          items: <DropdownMenuItem<int?>>[
                            DropdownMenuItem<int?>(
                              value: null,
                              child: Text(l.all),
                            ),
                            DropdownMenuItem<int?>(
                              value: 0,
                              child: Text(l.activeOnly),
                            ),
                            DropdownMenuItem<int?>(
                              value: 1,
                              child: Text(l.inactiveOnly),
                            ),
                          ],
                          onChanged: (int? v) =>
                              setSheetState(() => tempState = v),
                        ),
                        if (c.folders.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int?>(
                            isExpanded: true,
                            initialValue: tempFolder,
                            decoration: InputDecoration(
                              labelText: l.folderLabel,
                            ),
                            items: <DropdownMenuItem<int?>>[
                              DropdownMenuItem<int?>(
                                value: null,
                                child: Text(l.allFolders),
                              ),
                              ...c.folders.map(
                                (WallosFolder f) => DropdownMenuItem<int?>(
                                  value: f.id,
                                  child: Text(f.name),
                                ),
                              ),
                            ],
                            onChanged: (int? v) =>
                                setSheetState(() => tempFolder = v),
                          ),
                        ],
                        if (c.categories.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int?>(
                            isExpanded: true,
                            initialValue: tempCategory,
                            decoration: InputDecoration(
                              labelText: l.categoryLabel,
                            ),
                            items: <DropdownMenuItem<int?>>[
                              DropdownMenuItem<int?>(
                                value: null,
                                child: Text(l.allCategories),
                              ),
                              ...c.categories.map(
                                (WallosCategory cat) => DropdownMenuItem<int?>(
                                  value: cat.id,
                                  child: Text(cat.name),
                                ),
                              ),
                            ],
                            onChanged: (int? v) =>
                                setSheetState(() => tempCategory = v),
                          ),
                        ],
                        if (c.paymentMethods.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int?>(
                            isExpanded: true,
                            initialValue: tempPayment,
                            decoration: InputDecoration(
                              labelText: l.paymentMethodLabel,
                            ),
                            items: <DropdownMenuItem<int?>>[
                              DropdownMenuItem<int?>(
                                value: null,
                                child: Text(l.allPaymentMethods),
                              ),
                              ...c.paymentMethods.map(
                                (WallosPaymentMethod pm) =>
                                    DropdownMenuItem<int?>(
                                      value: pm.id,
                                      child: Text(pm.name),
                                    ),
                              ),
                            ],
                            onChanged: (int? v) =>
                                setSheetState(() => tempPayment = v),
                          ),
                        ],
                        if (c.household.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int?>(
                            isExpanded: true,
                            initialValue: tempMember,
                            decoration: InputDecoration(
                              labelText: l.payerLabel,
                            ),
                            items: <DropdownMenuItem<int?>>[
                              DropdownMenuItem<int?>(
                                value: null,
                                child: Text(l.allMembers),
                              ),
                              ...c.household.map(
                                (WallosHouseholdMember m) =>
                                    DropdownMenuItem<int?>(
                                      value: m.id,
                                      child: Text(m.name),
                                    ),
                              ),
                            ],
                            onChanged: (int? v) =>
                                setSheetState(() => tempMember = v),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  c.resetFilters();
                                  _searchCtrl.clear();
                                  Navigator.of(ctx).pop();
                                },
                                child: Text(l.clearButton),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton(
                                onPressed: () {
                                  c.setFilters(
                                    state: tempState,
                                    categoryId: tempCategory,
                                    paymentMethodId: tempPayment,
                                    memberId: tempMember,
                                    folderId: tempFolder,
                                  );
                                  Navigator.of(ctx).pop();
                                },
                                child: Text(l.applyButton),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openSortSheet() {
    final l = context.l10n;
    final sortOptions = <(String, String)>[
      ('next_payment', l.sortNextPayment),
      ('name', l.sortName),
      ('price', l.sortPrice),
      ('category_id', l.categoryLabel),
      ('payment_method_id', l.paymentMethodLabel),
      ('payer_user_id', l.payerLabel),
      ('inactive', l.sortInactive),
    ];

    unawaited(
      showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        builder: (BuildContext sheetContext) {
          final w = sheetContext.wallos;
          final sl = sheetContext.l10n;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    sl.sortByTitle,
                    style: TextStyle(
                      color: w.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...sortOptions.map(
                    ((String, String) opt) => ListTile(
                      dense: true,
                      title: Text(opt.$2),
                      trailing: widget.controller.sortBy == opt.$1
                          ? Icon(Icons.check, color: w.main)
                          : null,
                      onTap: () {
                        widget.controller.setSortBy(opt.$1);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openBulkActionsSheet() async {
    final c = widget.controller;
    final l = context.l10n;
    final w = context.wallos;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  '${l.bulkActionsButton} (${c.selectedSubscriptionIds.length})',
                  style: TextStyle(
                    color: w.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(l.bulkEnableNotifications),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    await c.bulkEditSelected(action: 'enable_notifications');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_off_outlined),
                  title: Text(l.bulkDisableNotifications),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    await c.bulkEditSelected(action: 'disable_notifications');
                  },
                ),
                if (c.categories.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: Text(l.bulkSetCategory),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      await _pickBulkCategory();
                    },
                  ),
                if (c.paymentMethods.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.credit_card_outlined),
                    title: Text(l.bulkSetPaymentMethod),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      await _pickBulkPaymentMethod();
                    },
                  ),
                ListTile(
                  leading: Icon(Icons.delete_outline, color: w.error),
                  title: Text(
                    l.bulkDeleteSelected,
                    style: TextStyle(color: w.error),
                  ),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    final count = c.selectedSubscriptionIds.length;
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (BuildContext dlgCtx) => AlertDialog(
                        title: Text(l.confirmDeleteTitle),
                        content: Text(l.confirmBulkDeleteMessage(count)),
                        actions: <Widget>[
                          TextButton(
                            onPressed: () => Navigator.of(dlgCtx).pop(false),
                            child: Text(l.cancelButton),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: w.error,
                            ),
                            onPressed: () => Navigator.of(dlgCtx).pop(true),
                            child: Text(l.deleteButton),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await c.bulkEditSelected(action: 'delete');
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickBulkCategory() async {
    final c = widget.controller;
    final picked = await showDialog<int>(
      context: context,
      builder: (BuildContext ctx) => SimpleDialog(
        title: Text(context.l10n.bulkSetCategory),
        children: c.categories
            .map(
              (WallosCategory cat) => SimpleDialogOption(
                onPressed: () => Navigator.of(ctx).pop(cat.id),
                child: Text(cat.name),
              ),
            )
            .toList(),
      ),
    );
    if (picked != null) {
      await c.bulkEditSelected(
        action: 'set_category',
        value: picked.toString(),
      );
    }
  }

  Future<void> _pickBulkPaymentMethod() async {
    final c = widget.controller;
    final picked = await showDialog<int>(
      context: context,
      builder: (BuildContext ctx) => SimpleDialog(
        title: Text(context.l10n.bulkSetPaymentMethod),
        children: c.paymentMethods
            .map(
              (WallosPaymentMethod pm) => SimpleDialogOption(
                onPressed: () => Navigator.of(ctx).pop(pm.id),
                child: Text(pm.name),
              ),
            )
            .toList(),
      ),
    );
    if (picked != null) {
      await c.bulkEditSelected(
        action: 'set_payment_method',
        value: picked.toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final c = widget.controller;
    final items = c.filteredSubscriptions;
    final monthlyFormatted = formatCurrencyAmount(
      c.filteredMonthlyTotal,
      c.mainCurrency,
      lang: c.languageCode,
    );

    return RefreshIndicator(
      onRefresh: c.refreshAll,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: c.setSearchQuery,
                        decoration: InputDecoration(
                          hintText: l.searchSubscriptionsHint,
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    c.setSearchQuery('');
                                  },
                                  icon: const Icon(Icons.close, size: 18),
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.outlined(
                      tooltip: l.filterTooltip,
                      onPressed: _openFilterSheet,
                      style: c.hasActiveFilters
                          ? IconButton.styleFrom(
                              side: BorderSide(color: w.main, width: 1.5),
                              foregroundColor: w.main,
                            )
                          : null,
                      icon: const Icon(Icons.filter_list),
                    ),
                    const SizedBox(width: 4),
                    IconButton.outlined(
                      tooltip: l.sortTooltip,
                      onPressed: _openSortSheet,
                      icon: const Icon(Icons.swap_vert),
                    ),
                    const SizedBox(width: 4),
                    IconButton.outlined(
                      tooltip: l.selectModeTooltip,
                      onPressed: items.isEmpty
                          ? null
                          : () => c.setSelectionMode(!c.isSelectionMode),
                      style: c.isSelectionMode
                          ? IconButton.styleFrom(
                              side: BorderSide(color: w.main, width: 1.5),
                              foregroundColor: w.main,
                            )
                          : null,
                      icon: const Icon(Icons.checklist_outlined),
                    ),
                  ],
                ),
                if (c.folders.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 34,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(l.allFolders),
                            selected: c.filterFolderId == null,
                            onSelected: (_) => c.setFilterFolderId(null),
                          ),
                        ),
                        ...c.folders.map((WallosFolder folder) {
                          final dotColor = _parseColor(folder.color, w.main);
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              avatar: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              label: Text('${folder.name} (${folder.count})'),
                              selected: c.filterFolderId == folder.id,
                              onSelected: (_) => c.setFilterFolderId(
                                c.filterFolderId == folder.id
                                    ? null
                                    : folder.id,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l.monthlySummaryShort(items.length, monthlyFormatted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: w.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (c.hasActiveFilters)
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          _searchCtrl.clear();
                          c.resetFilters();
                        },
                        child: Text(
                          l.resetFilter,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(24),
                    children: <Widget>[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: <Widget>[
                              Icon(
                                Icons.subscriptions_outlined,
                                size: 42,
                                color: w.textMuted,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l.noSubscriptionsTitle,
                                style: TextStyle(
                                  color: w.text,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                c.subscriptions.isEmpty
                                    ? l.noSubscriptionsEmptyHint
                                    : l.noSubscriptionsFilterHint,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: w.textMuted,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 14),
                              FilledButton.icon(
                                onPressed: () => unawaited(
                                  showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    useSafeArea: true,
                                    showDragHandle: true,
                                    builder: (_) =>
                                        SubscriptionFormSheet(controller: c),
                                  ),
                                ),
                                icon: const Icon(Icons.add),
                                label: Text(l.addSubscription),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      2,
                      16,
                      c.isSelectionMode ? 120 : 88,
                    ),
                    itemCount: items.length,
                    itemBuilder: (BuildContext context, int index) {
                      final sub = items[index];
                      final isSelected = c.selectedSubscriptionIds.contains(
                        sub.id,
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SubscriptionCard(
                          subscription: sub,
                          controller: c,
                          selectionMode: c.isSelectionMode,
                          selected: isSelected,
                          onLongPress: () =>
                              c.toggleSubscriptionSelection(sub.id),
                          onTap: () {
                            if (c.isSelectionMode) {
                              c.toggleSubscriptionSelection(sub.id);
                              return;
                            }
                            unawaited(
                              showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                useSafeArea: true,
                                showDragHandle: true,
                                builder: (_) => SubscriptionDetailSheet(
                                  subscription: sub,
                                  controller: c,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
          if (c.isSelectionMode)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: w.headerBackground,
                border: Border(top: BorderSide(color: w.boxBorder)),
              ),
              child: SafeArea(
                top: false,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      l.selectedCountLabel(c.selectedSubscriptionIds.length),
                      style: TextStyle(
                        color: w.text,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: const Size(0, 34),
                          ),
                          onPressed: c.selectAllFiltered,
                          child: Text(l.selectAllButton),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: const Size(0, 34),
                          ),
                          onPressed: c.clearSelection,
                          child: Text(l.cancelButton),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: const Size(0, 34),
                          ),
                          onPressed:
                              c.selectedSubscriptionIds.isEmpty || c.isMutating
                              ? null
                              : () => unawaited(_openBulkActionsSheet()),
                          child: Text(l.bulkActionsButton),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
