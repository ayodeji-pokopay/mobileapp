import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/models/business_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/format.dart';
import '../../../shared/widgets/async_slot.dart';
import '../../../shared/widgets/list_card.dart';
import '../../../shared/widgets/round_icon_button.dart';
import '../../merchant/presentation/merchant_providers.dart';

/// "0.5%" from 0.5, without trailing zeros.
String formatRate(num rate) {
  final s = rate.toStringAsFixed(2);
  final trimmed = s.contains('.')
      ? s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
      : s;
  return '$trimmed%';
}

/// The lowest percentage any terminal can be charged (percentage or tiered
/// fees), for "From 0.5%". Null when no terminal has a percentage fee.
num? lowestRate(Iterable<TerminalResponse> terminals) {
  num? best;
  for (final t in terminals) {
    final f = t.fees;
    if (f == null) continue;
    final rates = <num?>[
      if ((f.feeType ?? '').toUpperCase() == 'PERCENTAGE') f.percentage,
      if ((f.feeType ?? '').toUpperCase() == 'TIERED')
        for (final tier in f.tiers) tier.percentage,
    ].whereType<num>();
    for (final r in rates) {
      if (best == null || r < best) best = r;
    }
  }
  return best;
}

/// Plain-language fee rules for one terminal, one line per rule.
List<String> describeFees(TerminalFees f, AppLocalizations l10n) {
  // The backend allows a cap on any fee type.
  final cap = [
    if (f.capAmount != null && f.capAmount! > 0)
      l10n.feeCap(formatMoney(f.capAmount)),
  ];
  switch ((f.feeType ?? '').toUpperCase()) {
    case 'PERCENTAGE':
      final rate = formatRate(f.percentage ?? 0);
      return [
        f.capAmount != null && f.capAmount! > 0
            ? l10n.feePercentCapped(rate, formatMoney(f.capAmount))
            : l10n.feePercent(rate),
      ];
    case 'FLAT':
      return [l10n.feeFlat(formatMoney(f.flatFee)), ...cap];
    case 'TIERED':
      return [
        for (final t in f.tiers)
          '${t.to == null ? l10n.feeTierOpen(formatMoney(t.from)) : '${formatMoney(t.from)} – ${formatMoney(t.to)}'}: '
              '${formatRate(t.percentage ?? 0)}',
        ...cap,
      ];
    case 'NONE':
      return [l10n.feeNone];
    default:
      return [l10n.feeNone];
  }
}

/// What Pokopay charges on each terminal.
class PricingSheet extends ConsumerWidget {
  const PricingSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final terminals = ref.watch(terminalsProvider);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RoundIconButton(
              icon: LucideIcons.x,
              semanticLabel: l10n.commonClose,
              onTap: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 12),
            Text(l10n.pricingTitle, style: AppText.display(size: 26)),
            const SizedBox(height: 4),
            Text(
              l10n.pricingSubtitle,
              style: AppText.body(size: 14, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: AsyncSlot<List<TerminalResponse>>(
                value: terminals,
                loadingHeight: 200,
                onRetry: () => ref.invalidate(terminalsProvider),
                data: (list) {
                  final priced = list.where((t) => t.fees != null).toList();
                  return SingleChildScrollView(
                    child: ListCard(
                      children: [
                        for (final t in priced)
                          ListRow(
                            chevron: false,
                            leading: Icon(
                              LucideIcons.creditCard,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                            title: (t.label ?? '').isNotEmpty
                                ? t.label!
                                : l10n.terminalLabel(t.tid ?? ''),
                            subtitle: describeFees(t.fees!, l10n).join('\n'),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
