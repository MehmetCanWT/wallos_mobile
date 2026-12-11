import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/utils/format_utils.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_detail_sheet.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_logo.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({
    required this.controller,
    required this.onOpenSubscriptions,
    super.key,
  });

  final WallosController controller;
  final VoidCallback onOpenSubscriptions;

  void _openDetail(BuildContext context, WallosSubscription sub) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) =>
            SubscriptionDetailSheet(subscription: sub, controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final c = controller;
    final lang = c.languageCode;
    final mainCur = c.mainCurrency;
    final monthly = c.currentMonthlyCost?.monthlyCost ?? c.totalMonthlySpend;
    final yearly = monthly * 12;
    final budget = c.user?.budget ?? 0;
    final periodBudget = c.periodBudget;
    final overdue = c.overdueSubscriptions;
    final upcoming = c.upcomingSubscriptions;
    final savings = c.totalMonthlySavings;
    final username = (c.user?.username.trim().isNotEmpty ?? false)
        ? c.user!.username
        : 'Wallos';

    final budgetTarget = (periodBudget != null && periodBudget.periodBudget > 0)
        ? periodBudget.periodBudget
        : budget;
    final budgetUsed = (periodBudget != null && periodBudget.periodBudget > 0)
        ? periodBudget.amountNeededFullPeriod
        : monthly;
    final budgetRatio = budgetTarget > 0
        ? (budgetUsed / budgetTarget).clamp(0.0, 1.0)
        : 0.0;
    final overBudget = budgetTarget > 0 && budgetUsed > budgetTarget;
    final aiRecs =
        c.aiState?.recommendations ?? const <WallosAiRecommendation>[];

    return RefreshIndicator(
      onRefresh: c.refreshAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l.greeting(username),
                  style: TextStyle(
                    color: w.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (c.isAdmin)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: w.main.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: w.main.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.shield_outlined, size: 14, color: w.main),
                      const SizedBox(width: 4),
                      Text(
                        l.adminBadge,
                        style: TextStyle(
                          color: w.main,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (overdue.isNotEmpty) ...<Widget>[
            _SectionHeading(
              title: l.overdueRenewals,
              trailing: Text(
                '${overdue.length}',
                style: TextStyle(
                  color: w.error,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...overdue.map(
              (WallosSubscription sub) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _CompactDashRow(
                  subscription: sub,
                  controller: c,
                  accentBorder: w.error.withValues(alpha: 0.55),
                  onTap: () => _openDetail(context, sub),
                  quickAction: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 30),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: c.isMutating
                        ? null
                        : () => unawaited(
                            !sub.autoRenew
                                ? c.renewSubscription(sub.id)
                                : c.markPaid(sub.id),
                          ),
                    child: Text(
                      !sub.autoRenew ? l.renewButton : l.paidBadge,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          _SectionHeading(
            title: l.upcomingPayments,
            trailing: TextButton(
              onPressed: onOpenSubscriptions,
              child: Text(l.viewAll),
            ),
          ),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l.noUpcomingPayments,
                  style: TextStyle(color: w.textMuted, fontSize: 14),
                ),
              ),
            )
          else
            ...upcoming.map(
              (WallosSubscription sub) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _CompactDashRow(
                  subscription: sub,
                  controller: c,
                  onTap: () => _openDetail(context, sub),
                ),
              ),
            ),
          if (budgetTarget > 0) ...<Widget>[
            const SizedBox(height: 16),
            _SectionHeading(
              title: periodBudget?.useCustomPeriod == true
                  ? l.periodBudget
                  : l.monthlyBudget,
            ),
            const SizedBox(height: 8),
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
                            periodBudget?.periodLabel.isNotEmpty == true
                                ? periodBudget!.periodLabel
                                : l.usedBudget,
                            style: TextStyle(
                              color: w.textMuted,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${formatCurrencyAmount(budgetUsed, mainCur, lang: lang)} / ${formatCurrencyAmount(budgetTarget, mainCur, lang: lang)}',
                              maxLines: 1,
                              style: TextStyle(
                                color: overBudget ? w.error : w.text,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: budgetRatio,
                        minHeight: 8,
                        backgroundColor: w.surfaceHover,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          overBudget ? w.error : w.main,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      overBudget
                          ? l.budgetExceeded(
                              formatCurrencyAmount(
                                budgetUsed - budgetTarget,
                                mainCur,
                                lang: lang,
                              ),
                            )
                          : l.budgetRemaining(
                              formatCurrencyAmount(
                                budgetTarget - budgetUsed,
                                mainCur,
                                lang: lang,
                              ),
                            ),
                      style: TextStyle(
                        color: overBudget ? w.error : w.success,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _SectionHeading(title: l.yourSubscriptions),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: <Widget>[
              _StatTile(
                label: l.activeSubscriptions,
                value: '${c.activeSubscriptions.length}',
              ),
              _StatTile(
                label: l.monthlyTotal,
                value: formatCurrencyAmount(monthly, mainCur, lang: lang),
              ),
              _StatTile(
                label: l.yearlyTotal,
                value: formatCurrencyAmount(yearly, mainCur, lang: lang),
              ),
              _StatTile(
                label: l.inactiveSubscriptions,
                value: '${c.inactiveSubscriptions.length}',
              ),
            ],
          ),
          if (c.inactiveSubscriptions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            _SectionHeading(title: l.yourSavings),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: w.success.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.savings_outlined, color: w.success),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l.perMonthAmount(
                              formatCurrencyAmount(
                                savings,
                                mainCur,
                                lang: lang,
                              ),
                            ),
                            style: TextStyle(
                              color: w.text,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            l.yearlySavings(
                              formatCurrencyAmount(
                                savings * 12,
                                mainCur,
                                lang: lang,
                              ),
                            ),
                            style: TextStyle(color: w.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (aiRecs.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            _SectionHeading(title: l.aiRecommendationsTitle),
            const SizedBox(height: 8),
            ...aiRecs
                .take(2)
                .map(
                  (WallosAiRecommendation rec) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.auto_awesome_outlined,
                                  size: 16,
                                  color: w.main,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    rec.title,
                                    style: TextStyle(
                                      color: w.text,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (rec.description.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                rec.description,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: w.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: w.text,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  color: w.main,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: w.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactDashRow extends StatelessWidget {
  const _CompactDashRow({
    required this.subscription,
    required this.controller,
    required this.onTap,
    this.accentBorder,
    this.quickAction,
  });

  final WallosSubscription subscription;
  final WallosController controller;
  final VoidCallback onTap;
  final Color? accentBorder;
  final Widget? quickAction;

  String _relativeDueLabel(AppStrings l) {
    final next = subscription.nextPayment;
    if (next == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(next.year, next.month, next.day);
    final diff = due.difference(today).inDays;
    if (diff < 0) return l.dueOverdueDays(-diff);
    if (diff == 0) return l.dueToday;
    return l.dueInDays(diff);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final cur = controller.currenciesById[subscription.currencyId];
    final baseUrl = controller.serverConfig?.baseUrl ?? '';
    final converted =
        subscription.convertedPrice(
          currenciesById: controller.currenciesById,
          mainCurrencyId: controller.mainCurrencyId,
          convertCurrency: controller.settings.convertCurrency,
        ) ??
        subscription.price;
    final displayCur = controller.settings.convertCurrency
        ? (controller.mainCurrency ?? cur)
        : cur;
    final rel = _relativeDueLabel(l);

    return Material(
      color: w.boxBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: accentBorder ?? w.boxBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: <Widget>[
              SubscriptionLogo(
                name: subscription.name,
                logoUrl: subscription.resolvedLogoUrl(baseUrl),
                size: 38,
                square: controller.settings.squareIcons,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      subscription.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: w.text,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      rel.isNotEmpty
                          ? '${formatWallosDate(subscription.nextPayment, lang: controller.languageCode)} • $rel'
                          : formatWallosDate(
                              subscription.nextPayment,
                              lang: controller.languageCode,
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: w.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (quickAction != null) ...<Widget>[
                const SizedBox(width: 8),
                quickAction!,
              ],
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 102),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    formatCurrencyAmount(
                      converted,
                      displayCur,
                      lang: controller.languageCode,
                    ),
                    style: TextStyle(
                      color: w.text,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
