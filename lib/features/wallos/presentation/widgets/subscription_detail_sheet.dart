import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/core/utils/format_utils.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_form_sheet.dart';
import 'package:wallos_mobile/features/wallos/presentation/widgets/subscription_logo.dart';

class SubscriptionDetailSheet extends StatelessWidget {
  const SubscriptionDetailSheet({
    required this.subscription,
    required this.controller,
    super.key,
  });

  final WallosSubscription subscription;
  final WallosController controller;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final l = context.l10n;
    final lang = controller.languageCode;
    final currency = controller.currenciesById[subscription.currencyId];
    final baseUrl = controller.serverConfig?.baseUrl ?? '';
    final now = DateTime.now();
    final isPaid = subscription.isPaidThisCycle(now);
    final canMarkPaid =
        !subscription.isOneTime && !subscription.inactive && !isPaid;
    final canUnmarkPaid = !subscription.isOneTime && isPaid;
    final canRenew =
        !subscription.isOneTime &&
        !subscription.inactive &&
        !subscription.autoRenew;
    final folder = subscription.folderId != null
        ? controller.foldersById[subscription.folderId!]
        : null;
    final replacementSub = subscription.replacementSubscriptionId != null
        ? controller.subscriptionsById[subscription.replacementSubscriptionId!]
        : null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  SubscriptionLogo(
                    name: subscription.name,
                    logoUrl: subscription.resolvedLogoUrl(baseUrl),
                    size: 52,
                    square: controller.settings.squareIcons,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          subscription.name,
                          style: TextStyle(
                            color: w.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${formatCurrencyAmount(subscription.price, currency, lang: lang)} • ${subscription.billingCycleLabel(lang: lang)}',
                          style: TextStyle(
                            color: w.textMuted,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: w.surfaceHover,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: w.boxBorder),
                ),
                child: Column(
                  children: <Widget>[
                    _DetailRow(
                      label: l.nextPaymentLabel,
                      value: formatWallosDate(
                        subscription.nextPayment,
                        lang: lang,
                      ),
                    ),
                    _DetailRow(
                      label: l.startDateLabel,
                      value: formatWallosDate(
                        subscription.startDate,
                        lang: lang,
                      ),
                    ),
                    if (subscription.cancellationDate != null)
                      _DetailRow(
                        label: l.cancellationDateButton(''),
                        value: formatWallosDate(
                          subscription.cancellationDate,
                          lang: lang,
                        ),
                      ),
                    _DetailRow(
                      label: l.stateLabel,
                      value: subscription.inactive
                          ? l.inactiveStatus
                          : (subscription.autoRenew
                                ? l.autoRenewLabel
                                : l.manualRenewStatus),
                    ),
                    if (folder != null)
                      _DetailRow(label: l.folderLabel, value: folder.name),
                    if (subscription.categoryNames.isNotEmpty ||
                        subscription.categoryName.isNotEmpty)
                      _DetailRow(
                        label: l.categoryLabel,
                        value: subscription.categoryNames.isNotEmpty
                            ? subscription.categoryNames.join(', ')
                            : subscription.categoryName,
                      ),
                    if (subscription.paymentMethodName.isNotEmpty)
                      _DetailRow(
                        label: l.paymentMethodLabel,
                        value: subscription.paymentMethodName,
                      ),
                    if (subscription.payerUserNames.isNotEmpty ||
                        subscription.payerUserName.isNotEmpty)
                      _DetailRow(
                        label: l.payerShortLabel,
                        value: subscription.payerUserNames.isNotEmpty
                            ? subscription.payerUserNames.join(', ')
                            : subscription.payerUserName,
                      ),
                    if (replacementSub != null)
                      _DetailRow(
                        label: l.replacementSubLabel,
                        value: replacementSub.name,
                      ),
                    if (subscription.notify)
                      _DetailRow(
                        label: l.notificationLabel,
                        value: l.remindDaysBefore(
                          subscription.notifyDaysBefore,
                        ),
                      ),
                  ],
                ),
              ),
              if (subscription.notes.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  l.notesLabel,
                  style: TextStyle(
                    color: w.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: w.boxBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: w.boxBorder),
                  ),
                  child: Text(
                    subscription.notes.trim(),
                    style: TextStyle(color: w.text, fontSize: 13),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (subscription.url.trim().isNotEmpty) ...<Widget>[
                OutlinedButton.icon(
                  onPressed: () {
                    final uri = Uri.tryParse(subscription.url.trim());
                    if (uri != null) {
                      unawaited(
                        launchUrl(uri, mode: LaunchMode.externalApplication),
                      );
                    }
                  },
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(l.openLinkButton),
                ),
                const SizedBox(height: 8),
              ],
              if (canMarkPaid) ...<Widget>[
                FilledButton.icon(
                  onPressed: controller.isMutating
                      ? null
                      : () async {
                          Navigator.of(context).pop();
                          await controller.markPaid(subscription.id);
                        },
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(l.markPaidButton),
                ),
                const SizedBox(height: 8),
              ] else if (canUnmarkPaid) ...<Widget>[
                OutlinedButton.icon(
                  onPressed: controller.isMutating
                      ? null
                      : () async {
                          Navigator.of(context).pop();
                          await controller.unmarkPaid(subscription.id);
                        },
                  icon: const Icon(Icons.remove_done_outlined, size: 18),
                  label: Text(l.unmarkPaidButton),
                ),
                const SizedBox(height: 8),
              ],
              if (canRenew) ...<Widget>[
                OutlinedButton.icon(
                  onPressed: controller.isMutating
                      ? null
                      : () async {
                          Navigator.of(context).pop();
                          await controller.renewSubscription(subscription.id);
                        },
                  icon: const Icon(Icons.update, size: 18),
                  label: Text(l.renewButton),
                ),
                const SizedBox(height: 8),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: controller.isMutating
                        ? null
                        : () {
                            Navigator.of(context).pop();
                            unawaited(
                              showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                useSafeArea: true,
                                showDragHandle: true,
                                builder: (_) => SubscriptionFormSheet(
                                  controller: controller,
                                  existing: subscription,
                                ),
                              ),
                            );
                          },
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(l.editButton),
                  ),
                  OutlinedButton.icon(
                    onPressed: controller.isMutating
                        ? null
                        : () async {
                            Navigator.of(context).pop();
                            await controller.cloneSubscription(subscription);
                          },
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: Text(l.cloneButton),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: w.error,
                      side: BorderSide(color: w.error.withValues(alpha: 0.4)),
                    ),
                    onPressed: controller.isMutating
                        ? null
                        : () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (BuildContext dlgCtx) => AlertDialog(
                                title: Text(l.confirmDeleteTitle),
                                content: Text(
                                  l.confirmDeleteMessage(subscription.name),
                                ),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dlgCtx).pop(false),
                                    child: Text(l.cancelButton),
                                  ),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: w.error,
                                    ),
                                    onPressed: () =>
                                        Navigator.of(dlgCtx).pop(true),
                                    child: Text(l.deleteButton),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true && context.mounted) {
                              Navigator.of(context).pop();
                              await controller.deleteSubscription(
                                subscription.id,
                              );
                            }
                          },
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text(l.deleteButton),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: w.textMuted, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: w.text,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
