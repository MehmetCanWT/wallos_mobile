import 'dart:async';

import 'package:material_ui/material_ui.dart';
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
    final c = controller;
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

    return RefreshIndicator(
      onRefresh: c.refreshAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: <Widget>[
          Text(
            'Merhaba, $username',
            style: TextStyle(
              color: w.text,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          if (overdue.isNotEmpty) ...<Widget>[
            _SectionHeading(
              title: 'Geciken Yenilemeler',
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
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          _SectionHeading(
            title: 'Yaklaşan Ödemeler',
            trailing: TextButton(
              onPressed: onOpenSubscriptions,
              child: const Text('Tümünü Gör'),
            ),
          ),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Yaklaşan ödeme bulunamadı.',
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
                  ? 'Dönem Bütçesi'
                  : 'Aylık Bütçe',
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
                                : 'Kullanılan Bütçe',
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
                              '${formatCurrencyAmount(budgetUsed, mainCur)} / ${formatCurrencyAmount(budgetTarget, mainCur)}',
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
                          ? 'Bütçe ${formatCurrencyAmount(budgetUsed - budgetTarget, mainCur)} aşıldı'
                          : 'Kalan bütçe: ${formatCurrencyAmount(budgetTarget - budgetUsed, mainCur)}',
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
          const _SectionHeading(title: 'Aboneliklerin'),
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
                label: 'Aktif Abonelik',
                value: '${c.activeSubscriptions.length}',
              ),
              _StatTile(
                label: 'Aylık Toplam',
                value: formatCurrencyAmount(monthly, mainCur),
              ),
              _StatTile(
                label: 'Yıllık Toplam',
                value: formatCurrencyAmount(yearly, mainCur),
              ),
              _StatTile(
                label: 'Pasif Abonelik',
                value: '${c.inactiveSubscriptions.length}',
              ),
            ],
          ),
          if (c.inactiveSubscriptions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            const _SectionHeading(title: 'Tasarrufların'),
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
                            '${formatCurrencyAmount(savings, mainCur)} / ay',
                            style: TextStyle(
                              color: w.text,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Yıllık ${formatCurrencyAmount(savings * 12, mainCur)} tasarruf',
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
  });

  final WallosSubscription subscription;
  final WallosController controller;
  final VoidCallback onTap;
  final Color? accentBorder;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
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
                      formatWallosDate(subscription.nextPayment),
                      style: TextStyle(color: w.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    formatCurrencyAmount(converted, displayCur),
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
