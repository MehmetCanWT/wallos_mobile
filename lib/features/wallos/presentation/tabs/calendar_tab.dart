import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/utils/format_utils.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_detail_sheet.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_logo.dart';

class CalendarTab extends StatefulWidget {
  const CalendarTab({required this.controller, super.key});

  final WallosController controller;

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  late int _year;
  late int _month;
  int? _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
    _selectedDay = now.day;
  }

  void _changeMonth(int delta) {
    final next = DateTime(_year, _month + delta, 1);
    setState(() {
      _year = next.year;
      _month = next.month;
      _selectedDay = null;
    });
  }

  void _goToday() {
    final now = DateTime.now();
    setState(() {
      _year = now.year;
      _month = now.month;
      _selectedDay = now.day;
    });
  }

  Future<void> _copyIcalUrl() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final url = await widget.controller.fetchCalendarFeedUrl();
    if (!mounted) return;
    if (url == null || url.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l.icalUnavailable)));
      return;
    }
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(l.icalCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final c = widget.controller;
    final lang = c.languageCode;
    final now = DateTime.now();
    final weekStartsSunday = c.settings.weekStartsSunday;
    final daysInMonth = DateTime(_year, _month + 1, 0).day;
    final firstWeekday = DateTime(_year, _month, 1).weekday; // 1=Mon..7=Sun
    final leadingBlanks = weekStartsSunday
        ? (firstWeekday % 7)
        : (firstWeekday - 1);

    final dayLabels = l.weekdaysShort(weekStartsSunday: weekStartsSunday);

    final byDay = c.paymentsForMonth(_year, _month);
    final selectedEvents = _selectedDay != null
        ? (byDay[_selectedDay!] ?? const <WallosCalendarOccurrence>[])
        : const <WallosCalendarOccurrence>[];

    var monthPaymentCount = 0;
    var monthTotal = 0.0;
    var monthDueRemaining = 0.0;
    final todayDateOnly = DateTime(now.year, now.month, now.day);
    for (final entries in byDay.values) {
      for (final occ in entries) {
        monthPaymentCount++;
        monthTotal += occ.convertedAmount;
        if (!occ.date.isBefore(todayDateOnly) &&
            !occ.subscription.isPaidThisCycle(now)) {
          monthDueRemaining += occ.convertedAmount;
        }
      }
    }

    final budget = c.user?.budget ?? 0;
    final mainCur = c.mainCurrency;

    return RefreshIndicator(
      onRefresh: c.refreshAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  formatMonthYear(_year, _month, lang: lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: w.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton.outlined(
                tooltip: l.copyIcalTooltip,
                onPressed: () => unawaited(_copyIcalUrl()),
                icon: const Icon(Icons.rss_feed_outlined, size: 18),
              ),
              const SizedBox(width: 4),
              OutlinedButton(
                onPressed: _goToday,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                ),
                child: Text(l.today),
              ),
              const SizedBox(width: 4),
              IconButton.outlined(
                tooltip: l.previousMonth,
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              const SizedBox(width: 4),
              IconButton.outlined(
                tooltip: l.nextMonth,
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: <Widget>[
                  Row(
                    children: dayLabels
                        .map(
                          (String label) => Expanded(
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    color: w.textMuted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 4),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                          childAspectRatio: 0.92,
                        ),
                    itemCount: leadingBlanks + daysInMonth,
                    itemBuilder: (BuildContext context, int idx) {
                      if (idx < leadingBlanks) {
                        return const SizedBox.shrink();
                      }
                      final day = idx - leadingBlanks + 1;
                      final events = byDay[day] ?? const [];
                      final isToday =
                          now.year == _year &&
                          now.month == _month &&
                          now.day == day;
                      final isSelected = _selectedDay == day;
                      final dayDate = DateTime(_year, _month, day);
                      final hasOverdue =
                          events.isNotEmpty &&
                          dayDate.isBefore(todayDateOnly) &&
                          events.any(
                            (WallosCalendarOccurrence e) =>
                                !e.subscription.isPaidThisCycle(now),
                          );
                      final allPaid =
                          events.isNotEmpty &&
                          events.every(
                            (WallosCalendarOccurrence e) =>
                                e.subscription.isPaidThisCycle(now),
                          );
                      final badgeColor = hasOverdue
                          ? w.error
                          : (allPaid ? w.success : w.main);

                      return Material(
                        color: isSelected
                            ? w.main.withValues(alpha: 0.16)
                            : (isToday ? w.surfaceHover : Colors.transparent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected
                                ? w.main
                                : (isToday
                                      ? w.main.withValues(alpha: 0.45)
                                      : w.boxBorder.withValues(alpha: 0.5)),
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setState(() => _selectedDay = day),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  '$day',
                                  style: TextStyle(
                                    color: isToday ? w.main : w.text,
                                    fontWeight: isToday || isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                                if (events.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: badgeColor,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${events.length}',
                                      style: TextStyle(
                                        color: w.textInverted,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          if (_selectedDay != null) ...<Widget>[
            const SizedBox(height: 14),
            Text(
              l.dayPaymentsHeading(
                _selectedDay!,
                formatMonthYear(_year, _month, lang: lang),
              ),
              style: TextStyle(
                color: w.text,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            if (selectedEvents.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    l.noPaymentsOnDay,
                    style: TextStyle(color: w.textMuted, fontSize: 13),
                  ),
                ),
              )
            else
              ...selectedEvents.map((WallosCalendarOccurrence occ) {
                final isPaid = occ.subscription.isPaidThisCycle(now);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: w.boxBackground,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: w.boxBorder),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => unawaited(
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          useSafeArea: true,
                          showDragHandle: true,
                          builder: (_) => SubscriptionDetailSheet(
                            subscription: occ.subscription,
                            controller: c,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: <Widget>[
                            SubscriptionLogo(
                              name: occ.subscription.name,
                              logoUrl: occ.subscription.resolvedLogoUrl(
                                c.serverConfig?.baseUrl ?? '',
                              ),
                              size: 36,
                              square: c.settings.squareIcons,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Row(
                                children: <Widget>[
                                  Flexible(
                                    child: Text(
                                      occ.subscription.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: w.text,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (isPaid) ...<Widget>[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.check_circle,
                                      size: 14,
                                      color: w.success,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              formatCurrencyAmount(
                                occ.convertedAmount,
                                mainCur,
                                lang: lang,
                              ),
                              style: TextStyle(
                                color: w.text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
          if (budget > 0 && monthTotal > budget) ...<Widget>[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: w.warning.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: w.warning.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.warning_amber_rounded, color: w.warning),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.calendarOverBudgetWarning(
                        formatCurrencyAmount(monthTotal, mainCur, lang: lang),
                        formatCurrencyAmount(budget, mainCur, lang: lang),
                      ),
                      style: TextStyle(
                        color: w.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            l.monthlyStatsTitle,
            style: TextStyle(
              color: w.text,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: _MiniStatCard(
                  label: l.paymentCountLabel,
                  value: '$monthPaymentCount',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStatCard(
                  label: l.monthTotalLabel,
                  value: formatCurrencyAmount(monthTotal, mainCur, lang: lang),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStatCard(
                  label: l.amountDueLabel,
                  value: formatCurrencyAmount(
                    monthDueRemaining,
                    mainCur,
                    lang: lang,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  color: w.main,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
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
              style: TextStyle(color: w.textMuted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
