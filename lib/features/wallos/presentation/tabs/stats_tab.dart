import 'dart:async';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/utils/format_utils.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';

class StatsTab extends StatelessWidget {
  const StatsTab({required this.controller, super.key});

  final WallosController controller;

  static const List<Color> _chartColors = <Color>[
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFFF59E0B),
    Color(0xFF6D4AFF),
    Color(0xFFF45A40),
    Color(0xFF0EA5E9),
    Color(0xFFEC4899),
    Color(0xFF14B8A6),
  ];

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final c = controller;
    final lang = c.languageCode;
    final mainCur = c.mainCurrency;
    final active = c.activeSubscriptions;
    final inactive = c.inactiveSubscriptions;
    final currenciesById = c.currenciesById;
    final mainCurrencyId = c.mainCurrencyId;

    final totalMonthly = c.totalMonthlySpend;
    final totalYearly = totalMonthly * 12;
    final costPerDay = totalMonthly / 30.0;
    final avgCost = active.isNotEmpty ? totalMonthly / active.length : 0.0;
    final manualCount = active
        .where((WallosSubscription s) => !s.autoRenew && !s.isOneTime)
        .length;
    final budget = c.user?.budget ?? 0;
    final budgetRemaining = budget - totalMonthly;

    WallosSubscription? mostExpensive;
    WallosSubscription? cheapest;
    double mostExpValue = -1;
    double cheapestValue = double.infinity;

    final categoryTotals = <String, double>{};
    final memberTotals = <String, double>{};
    final methodTotals = <String, double>{};

    for (final sub in active) {
      final monthlyEq = sub.monthlyEquivalentPrice(
        currenciesById: currenciesById,
        mainCurrencyId: mainCurrencyId,
      );
      if (monthlyEq > mostExpValue) {
        mostExpValue = monthlyEq;
        mostExpensive = sub;
      }
      if (monthlyEq > 0 && monthlyEq < cheapestValue) {
        cheapestValue = monthlyEq;
        cheapest = sub;
      }

      final catLabel = sub.categoryName.trim().isNotEmpty
          ? sub.categoryName.trim()
          : l.otherLabel;
      categoryTotals[catLabel] = (categoryTotals[catLabel] ?? 0) + monthlyEq;

      final payerLabel = sub.payerUserName.trim().isNotEmpty
          ? sub.payerUserName.trim()
          : l.unspecifiedLabel;
      memberTotals[payerLabel] = (memberTotals[payerLabel] ?? 0) + monthlyEq;

      final pmLabel = sub.paymentMethodName.trim().isNotEmpty
          ? sub.paymentMethodName.trim()
          : l.otherLabel;
      methodTotals[pmLabel] = (methodTotals[pmLabel] ?? 0) + monthlyEq;
    }

    final sortedCats = categoryTotals.entries.toList()
      ..sort(
        (MapEntry<String, double> a, MapEntry<String, double> b) =>
            b.value.compareTo(a.value),
      );
    final sortedMembers = memberTotals.entries.toList()
      ..sort(
        (MapEntry<String, double> a, MapEntry<String, double> b) =>
            b.value.compareTo(a.value),
      );
    final sortedMethods = methodTotals.entries.toList()
      ..sort(
        (MapEntry<String, double> a, MapEntry<String, double> b) =>
            b.value.compareTo(a.value),
      );

    final savingsMonthly = c.totalMonthlySavings;
    final projections = c.projectedMonthlyTotals(months: 6);
    final maxProjected = projections.fold<double>(
      0,
      (double prev, WallosMonthlyProjection p) => math.max(prev, p.total),
    );
    final aiRecs =
        c.aiState?.recommendations ?? const <WallosAiRecommendation>[];

    return RefreshIndicator(
      onRefresh: c.refreshAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: <Widget>[
          Text(
            l.generalStatsTitle,
            style: TextStyle(
              color: w.text,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: <Widget>[
              _KpiCard(label: l.activeSubscriptions, value: '${active.length}'),
              _KpiCard(
                label: l.monthlyCostLabel,
                value: formatCurrencyAmount(totalMonthly, mainCur, lang: lang),
              ),
              _KpiCard(
                label: l.yearlyCostLabel,
                value: formatCurrencyAmount(totalYearly, mainCur, lang: lang),
              ),
              _KpiCard(
                label: l.dailyCostLabel,
                value: formatCurrencyAmount(costPerDay, mainCur, lang: lang),
              ),
              _KpiCard(
                label: l.averageCostLabel,
                value: formatCurrencyAmount(avgCost, mainCur, lang: lang),
              ),
              _KpiCard(label: l.manualRenewalsLabel, value: '$manualCount'),
              if (budget > 0)
                _KpiCard(
                  label: l.budgetRemainingCardLabel,
                  value: formatCurrencyAmount(
                    budgetRemaining,
                    mainCur,
                    lang: lang,
                  ),
                ),
              if (mostExpensive != null)
                _KpiCard(
                  label: l.mostExpensiveLabel(mostExpensive.name),
                  value: formatCurrencyAmount(
                    mostExpValue,
                    mainCur,
                    lang: lang,
                  ),
                ),
              if (cheapest != null)
                _KpiCard(
                  label: l.cheapestLabel(cheapest.name),
                  value: formatCurrencyAmount(
                    cheapestValue,
                    mainCur,
                    lang: lang,
                  ),
                ),
            ],
          ),
          if (maxProjected > 0) ...<Widget>[
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      l.sixMonthProjectionTitle,
                      style: TextStyle(
                        color: w.text,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 165,
                      child: BarChart(
                        BarChartData(
                          maxY: maxProjected * 1.2,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (_) =>
                                FlLine(color: w.boxBorder, strokeWidth: 1),
                          ),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget:
                                    (double value, TitleMeta meta) {
                                      final idx = value.toInt();
                                      if (idx < 0 ||
                                          idx >= projections.length) {
                                        return const SizedBox.shrink();
                                      }
                                      final p = projections[idx];
                                      final label = formatMonthYear(
                                        p.year,
                                        p.month,
                                        lang: lang,
                                      ).split(' ').first;
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          label.substring(
                                            0,
                                            math.min(3, label.length),
                                          ),
                                          style: TextStyle(
                                            color: w.textMuted,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      );
                                    },
                              ),
                            ),
                          ),
                          barGroups: List<BarChartGroupData>.generate(
                            projections.length,
                            (int idx) {
                              final p = projections[idx];
                              return BarChartGroupData(
                                x: idx,
                                barRods: <BarChartRodData>[
                                  BarChartRodData(
                                    toY: p.total,
                                    width: 18,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(6),
                                    ),
                                    color: w.main,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          if (sortedCats.isNotEmpty && totalMonthly > 0) ...<Widget>[
            _BreakdownCard(
              title: l.categoryBreakdown,
              lang: lang,
              headerWidget: SizedBox(
                height: 170,
                child: PieChart(
                  PieChartData(
                    centerSpaceRadius: 40,
                    sectionsSpace: 2,
                    sections: List<PieChartSectionData>.generate(
                      sortedCats.length,
                      (int idx) {
                        final item = sortedCats[idx];
                        final pct = (item.value / totalMonthly) * 100;
                        return PieChartSectionData(
                          color: _chartColors[idx % _chartColors.length],
                          value: item.value,
                          radius: 36,
                          title: pct >= 8 ? '${pct.toStringAsFixed(0)}%' : '',
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              entries: sortedCats,
              total: totalMonthly,
              currency: mainCur,
              colors: _chartColors,
            ),
            const SizedBox(height: 14),
          ],
          if (sortedMethods.isNotEmpty && totalMonthly > 0) ...<Widget>[
            _BreakdownCard(
              title: l.paymentMethodBreakdown,
              lang: lang,
              entries: sortedMethods,
              total: totalMonthly,
              currency: mainCur,
              colors: _chartColors,
            ),
            const SizedBox(height: 14),
          ],
          if (sortedMembers.isNotEmpty && totalMonthly > 0) ...<Widget>[
            _BreakdownCard(
              title: l.householdBreakdown,
              lang: lang,
              entries: sortedMembers,
              total: totalMonthly,
              currency: mainCur,
              colors: _chartColors,
            ),
            const SizedBox(height: 14),
          ],
          if (inactive.isNotEmpty) ...<Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l.savingsSummaryTitle(inactive.length),
                      style: TextStyle(
                        color: w.text,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.savingsMonthlyYearly(
                        formatCurrencyAmount(
                          savingsMonthly,
                          mainCur,
                          lang: lang,
                        ),
                        formatCurrencyAmount(
                          savingsMonthly * 12,
                          mainCur,
                          lang: lang,
                        ),
                      ),
                      style: TextStyle(
                        color: w.success,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (aiRecs.isNotEmpty)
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
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...aiRecs.map(
                      (WallosAiRecommendation rec) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    rec.title,
                                    style: TextStyle(
                                      color: w.text,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (rec.description.isNotEmpty)
                                    Text(
                                      rec.description,
                                      style: TextStyle(
                                        color: w.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: c.isMutating
                                  ? null
                                  : () => unawaited(
                                      c.deleteAiRecommendation(rec.id),
                                    ),
                              icon: Icon(
                                Icons.close,
                                size: 17,
                                color: w.textMuted,
                              ),
                            ),
                          ],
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
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.label, required this.value});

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
                  fontSize: 19,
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
              style: TextStyle(color: w.textMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.title,
    required this.lang,
    required this.entries,
    required this.total,
    required this.currency,
    required this.colors,
    this.headerWidget,
  });

  final String title;
  final String lang;
  final List<MapEntry<String, double>> entries;
  final double total;
  final WallosCurrency? currency;
  final List<Color> colors;
  final Widget? headerWidget;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              title,
              style: TextStyle(
                color: w.text,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            if (headerWidget != null) ...<Widget>[
              const SizedBox(height: 12),
              headerWidget!,
            ],
            const SizedBox(height: 12),
            ...List<Widget>.generate(entries.length, (int i) {
              final entry = entries[i];
              final ratio = total > 0
                  ? (entry.value / total).clamp(0.0, 1.0)
                  : 0.0;
              final barColor = colors[i % colors.length];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: barColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.key,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: w.text,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${formatCurrencyAmount(entry.value, currency, lang: lang)} (${(ratio * 100).toStringAsFixed(0)}%)',
                              maxLines: 1,
                              style: TextStyle(
                                color: w.textMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                        backgroundColor: w.surfaceHover,
                        valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
