import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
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
    final c = controller;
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
          : 'Diğer';
      categoryTotals[catLabel] = (categoryTotals[catLabel] ?? 0) + monthlyEq;

      final payerLabel = sub.payerUserName.trim().isNotEmpty
          ? sub.payerUserName.trim()
          : 'Belirtilmemiş';
      memberTotals[payerLabel] = (memberTotals[payerLabel] ?? 0) + monthlyEq;

      final pmLabel = sub.paymentMethodName.trim().isNotEmpty
          ? sub.paymentMethodName.trim()
          : 'Diğer';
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

    return RefreshIndicator(
      onRefresh: c.refreshAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: <Widget>[
          Text(
            'Genel İstatistikler',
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
              _KpiCard(label: 'Aktif Abonelik', value: '${active.length}'),
              _KpiCard(
                label: 'Aylık Maliyet',
                value: formatCurrencyAmount(totalMonthly, mainCur),
              ),
              _KpiCard(
                label: 'Yıllık Maliyet',
                value: formatCurrencyAmount(totalYearly, mainCur),
              ),
              _KpiCard(
                label: 'Günlük Maliyet',
                value: formatCurrencyAmount(costPerDay, mainCur),
              ),
              _KpiCard(
                label: 'Ortalama Maliyet',
                value: formatCurrencyAmount(avgCost, mainCur),
              ),
              _KpiCard(label: 'Manuel Yenileme', value: '$manualCount'),
              if (mostExpensive != null)
                _KpiCard(
                  label: 'En Pahalı (${mostExpensive.name})',
                  value: formatCurrencyAmount(mostExpValue, mainCur),
                ),
              if (cheapest != null)
                _KpiCard(
                  label: 'En Ucuz (${cheapest.name})',
                  value: formatCurrencyAmount(cheapestValue, mainCur),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (sortedCats.isNotEmpty && totalMonthly > 0) ...<Widget>[
            _BreakdownCard(
              title: 'Kategori Dağılımı',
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
              title: 'Ödeme Yöntemine Göre Dağılım',
              entries: sortedMethods,
              total: totalMonthly,
              currency: mainCur,
              colors: _chartColors,
            ),
            const SizedBox(height: 14),
          ],
          if (sortedMembers.isNotEmpty && totalMonthly > 0) ...<Widget>[
            _BreakdownCard(
              title: 'Hane Üyesine Göre Dağılım',
              entries: sortedMembers,
              total: totalMonthly,
              currency: mainCur,
              colors: _chartColors,
            ),
            const SizedBox(height: 14),
          ],
          if (inactive.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Tasarrufların (${inactive.length} Pasif)',
                      style: TextStyle(
                        color: w.text,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Aylık: ${formatCurrencyAmount(savingsMonthly, mainCur)} • Yıllık: ${formatCurrencyAmount(savingsMonthly * 12, mainCur)}',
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
    required this.entries,
    required this.total,
    required this.currency,
    required this.colors,
    this.headerWidget,
  });

  final String title;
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
                              '${formatCurrencyAmount(entry.value, currency)} (${(ratio * 100).toStringAsFixed(0)}%)',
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
