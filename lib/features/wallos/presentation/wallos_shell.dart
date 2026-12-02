import 'dart:async';

import 'package:material_ui/material_ui.dart';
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
            tooltip: isDark ? 'Açık Mod' : 'Koyu Mod',
            onPressed: () => unawaited(c.toggleLightDark()),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Yenile',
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
                child: CircleAvatar(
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
              ),
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          if (c.errorMessage != null && c.errorMessage!.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
              tooltip: 'Abonelik Ekle',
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
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Panel',
            ),
            NavigationDestination(
              icon: Icon(Icons.subscriptions_outlined),
              selectedIcon: Icon(Icons.subscriptions),
              label: 'Abonelikler',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Takvim',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'İstatistik',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Ayarlar',
            ),
          ],
        ),
      ),
    );
  }
}
