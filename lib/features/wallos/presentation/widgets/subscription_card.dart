import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/utils/format_utils.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_logo.dart';

class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({
    required this.subscription,
    required this.controller,
    required this.onTap,
    this.onLongPress,
    this.selectionMode = false,
    this.selected = false,
    super.key,
  });

  final WallosSubscription subscription;
  final WallosController controller;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool selectionMode;
  final bool selected;

  Color? _parseFolderColor(String? raw) {
    if (raw == null) return null;
    final clean = raw.trim().replaceFirst('#', '');
    if (clean.length == 6) {
      final v = int.tryParse('FF$clean', radix: 16);
      if (v != null) return Color(v);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final lang = controller.languageCode;
    final settings = controller.settings;
    final baseUrl = controller.serverConfig?.baseUrl ?? '';
    final currenciesById = controller.currenciesById;
    final currency = currenciesById[subscription.currencyId];
    final mainCurrency = controller.mainCurrency;
    final folder = subscription.folderId != null
        ? controller.foldersById[subscription.folderId!]
        : null;
    final folderColor = _parseFolderColor(folder?.color);

    final displayPrice = settings.monthlyPrice
        ? subscription.monthlyEquivalentPrice(
            currenciesById: currenciesById,
            mainCurrencyId: controller.mainCurrencyId,
            convertCurrency: settings.convertCurrency,
          )
        : (subscription.convertedPrice(
                currenciesById: currenciesById,
                mainCurrencyId: controller.mainCurrencyId,
                convertCurrency: settings.convertCurrency,
              ) ??
              subscription.price);

    final displayCurrency = (settings.convertCurrency || settings.monthlyPrice)
        ? (mainCurrency ?? currency)
        : currency;

    final showOriginal =
        settings.showOriginalPrice &&
        settings.convertCurrency &&
        subscription.currencyId != controller.mainCurrencyId;

    final now = DateTime.now();
    final progress = settings.showSubscriptionProgress
        ? subscription.progressPercent(now)
        : 0.0;
    final isPaid = subscription.isPaidThisCycle(now);

    String? dueTag;
    Color dueColor = w.textMuted;
    if (!subscription.inactive && subscription.nextPayment != null) {
      final today = DateTime(now.year, now.month, now.day);
      final next = DateTime(
        subscription.nextPayment!.year,
        subscription.nextPayment!.month,
        subscription.nextPayment!.day,
      );
      final diff = next.difference(today).inDays;
      if (diff < 0 && !subscription.isOneTime && !isPaid) {
        dueTag = l.dueOverdueDays(-diff);
        dueColor = w.error;
      } else if (diff == 0) {
        dueTag = l.dueToday;
        dueColor = w.main;
      } else if (diff > 0 && diff <= 7) {
        dueTag = l.dueInDays(diff);
        dueColor = w.main;
      }
    }

    return Opacity(
      opacity: subscription.inactive ? 0.58 : 1.0,
      child: Material(
        color: selected ? w.main.withValues(alpha: 0.08) : w.boxBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? w.main : w.boxBorder,
            width: selected ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: <Widget>[
                    if (selectionMode) ...<Widget>[
                      Icon(
                        selected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: selected ? w.main : w.textMuted,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                    ],
                    SubscriptionLogo(
                      name: subscription.name,
                      logoUrl: subscription.resolvedLogoUrl(baseUrl),
                      square: settings.squareIcons,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              if (folderColor != null) ...<Widget>[
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: folderColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  subscription.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: w.text,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              if (isPaid) ...<Widget>[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: w.success.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    l.paidBadge,
                                    style: TextStyle(
                                      color: w.success,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text.rich(
                                TextSpan(
                                  children: <InlineSpan>[
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          right: 3,
                                        ),
                                        child: Icon(
                                          subscription.isOneTime
                                              ? Icons.receipt_long_outlined
                                              : (subscription.autoRenew
                                                    ? Icons.autorenew
                                                    : Icons
                                                          .pan_tool_alt_outlined),
                                          size: 13,
                                          color: w.textMuted,
                                        ),
                                      ),
                                    ),
                                    TextSpan(
                                      text: subscription.billingCycleLabel(
                                        lang: lang,
                                      ),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: w.textMuted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                formatWallosDate(
                                  subscription.nextPayment,
                                  lang: lang,
                                ),
                                style: TextStyle(
                                  color: w.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                              if (dueTag != null)
                                Text(
                                  dueTag,
                                  style: TextStyle(
                                    color: dueColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 116),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              formatCurrencyAmount(
                                displayPrice,
                                displayCurrency,
                                lang: lang,
                              ),
                              maxLines: 1,
                              style: TextStyle(
                                color: w.text,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                fontFeatures: const <FontFeature>[
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          if (showOriginal)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                '(${formatCurrencyAmount(subscription.price, currency, lang: lang)})',
                                maxLines: 1,
                                style: TextStyle(
                                  color: w.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            )
                          else if (subscription.categoryName.isNotEmpty)
                            Text(
                              subscription.categoryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: w.textMuted,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (settings.showSubscriptionProgress &&
                  !subscription.inactive &&
                  !subscription.isOneTime)
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 3,
                  backgroundColor: w.surfaceHover,
                  valueColor: AlwaysStoppedAnimation<Color>(w.main),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
