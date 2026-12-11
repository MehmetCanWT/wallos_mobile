import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/widgets/wallos_logo.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/presentation/tabs/calendar_tab.dart';
import 'package:wallos_mobile/features/wallos/presentation/tabs/dashboard_tab.dart';
import 'package:wallos_mobile/features/wallos/presentation/tabs/settings_tab.dart';
import 'package:wallos_mobile/features/wallos/presentation/tabs/stats_tab.dart';
import 'package:wallos_mobile/features/wallos/presentation/tabs/subscriptions_tab.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_form_sheet.dart';

class WallosShell extends StatefulWidget {
  const WallosShell({required this.controller, super.key});

  final WallosController controller;

  @override
  State<WallosShell> createState() => _WallosShellState();
}

class _WallosShellState extends State<WallosShell> {
  int _index = 0;

  void _openAddSheet() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => SubscriptionFormSheet(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final c = widget.controller;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final body = switch (_index) {
      0 => DashboardTab(
        controller: c,
        onOpenSubscriptions: () => setState(() => _index = 1),
      ),
      1 => SubscriptionsTab(controller: c),
      2 => CalendarTab(controller: c),
      3 => StatsTab(controller: c),
      _ => SettingsTab(controller: c),
    };

    return Scaffold(
      appBar: AppBar(
        title: const WallosLogo(height: 28),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: w.boxBorder),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: isDark ? l.lightMode : l.darkMode,
            onPressed: () => unawaited(c.toggleLightDark()),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: l.refresh,
            onPressed: c.isRefreshing ? null : () => unawaited(c.refreshAll()),
            icon: c.isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
          if (c.user != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => setState(() => _index = 4),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: w.main.withValues(alpha: 0.16),
                      child: Text(
                        c.user!.username.trim().isNotEmpty
                            ? c.user!.username.trim()[0].toUpperCase()
                            : 'W',
                        style: TextStyle(
                          color: w.main,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (c.isAdmin)
                      Positioned(
                        right: -3,
                        bottom: -3,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: w.main,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: w.headerBackground,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.shield,
                            size: 9,
                            color: w.textInverted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          if (c.errorMessage != null && c.errorMessage!.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: w.error.withValues(alpha: 0.12),
              child: Row(
                children: <Widget>[
                  Icon(Icons.error_outline, size: 16, color: w.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      c.errorMessage!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: w.error, fontSize: 12),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 16,
                    color: w.error,
                    onPressed: c.clearError,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 970),
                child: body,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: (_index == 0 || _index == 1)
          ? FloatingActionButton(
              tooltip: l.addSubscription,
              backgroundColor: w.main,
              foregroundColor: w.textInverted,
              onPressed: _openAddSheet,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: w.boxBorder)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (int next) => setState(() => _index = next),
          destinations: <NavigationDestination>[
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l.navDashboard,
            ),
            NavigationDestination(
              icon: const Icon(Icons.subscriptions_outlined),
              selectedIcon: const Icon(Icons.subscriptions),
              label: l.navSubscriptions,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month),
              label: l.navCalendar,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_outlined),
              selectedIcon: const Icon(Icons.bar_chart),
              label: l.navStats,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: l.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
