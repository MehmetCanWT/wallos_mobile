import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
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

  void _openFilterSheet() {
    final c = widget.controller;
    var tempState = c.filterState;
    var tempCategory = c.filterCategoryId;
    var tempPayment = c.filterPaymentMethodId;
    var tempMember = c.filterMemberId;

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

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final c = widget.controller;
    final items = c.filteredSubscriptions;

    return RefreshIndicator(
      onRefresh: c.refreshAll,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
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
                    const SizedBox(width: 8),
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
                  ],
                ),
                if (c.hasActiveFilters) ...<Widget>[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        l.resultsShowing(items.length),
                        style: TextStyle(color: w.textMuted, fontSize: 12),
                      ),
                      ActionChip(
                        label: Text(l.resetFilter),
                        onPressed: () {
                          _searchCtrl.clear();
                          c.resetFilters();
                        },
                      ),
                    ],
                  ),
                ],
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
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 88),
                    itemCount: items.length,
                    itemBuilder: (BuildContext context, int index) {
                      final sub = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SubscriptionCard(
                          subscription: sub,
                          controller: c,
                          onTap: () => unawaited(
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
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
