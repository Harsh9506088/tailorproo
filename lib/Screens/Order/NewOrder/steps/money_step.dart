import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../../AppColors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../Core/Theme/tokens.dart';
import '../../../../Core/UI/garment_glyph.dart';
import '../garment_words.dart';
import '../inch_format.dart';
import '../new_order_draft.dart';
import '../widgets/number_pad.dart';

final _rupees = NumberFormat.decimalPattern('en_IN');

String formatRupees(double value) => '₹${_rupees.format(value.round())}';

/// Step 6: the price of each garment and the advance taken, typed on a
/// keypad, with the total and the balance always in view.
class MoneyStep extends StatefulWidget {
  const MoneyStep({super.key, required this.draft});

  final NewOrderDraft draft;

  @override
  State<MoneyStep> createState() => _MoneyStepState();
}

class _MoneyStepState extends State<MoneyStep> {
  /// Which amount the keypad types into: an item's index, or -1 for advance.
  late int _target = widget.draft.items.indexWhere((i) => i.priceValue <= 0);

  void _press(String key) {
    final draft = widget.draft;
    if (_target >= 0) {
      final item = draft.items[_target];
      draft.setPrice(item, TypedNumber.press(item.price, key));
    } else {
      draft.setAdvance(TypedNumber.press(draft.advance, key));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: widget.draft,
      builder: (context, _) {
        final draft = widget.draft;
        final tooMuchAdvance = draft.advanceValue > draft.total;
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                children: [
                  for (var i = 0; i < draft.items.length; i++)
                    _AmountRow(
                      leading: GarmentGlyph(draft.items[i].garment.name, size: 28, color: TpColors.inkMuted),
                      title: '${GarmentWords.garment(context, draft.items[i].garment.name)} × ${draft.items[i].quantity}',
                      caption: l10n.wizPricePerPiece,
                      value: draft.items[i].price,
                      trailing: draft.items[i].quantity > 1 && draft.items[i].priceValue > 0
                          ? '= ${formatRupees(draft.items[i].lineTotal)}'
                          : null,
                      selected: _target == i,
                      onTap: () => setState(() => _target = i),
                    ),
                  const SizedBox(height: 4),
                  _AmountRow(
                    leading: const Icon(Icons.payments_outlined, size: 28, color: TpColors.inkMuted),
                    title: l10n.wizAdvance,
                    value: draft.advance,
                    selected: _target == -1,
                    onTap: () => setState(() => _target = -1),
                  ),
                  const SizedBox(height: 12),
                  _Totals(total: draft.total, balance: draft.balance),
                  if (tooMuchAdvance || !draft.allPriced)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        tooMuchAdvance ? l10n.wizAdvanceTooHigh : l10n.wizEnterPrices,
                        textAlign: TextAlign.center,
                        style: AppFonts.style(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: tooMuchAdvance ? Colors.red.shade700 : AppColors.black.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            NumberPad(onKey: _press),
          ],
        );
      },
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.leading,
    required this.title,
    required this.value,
    required this.selected,
    required this.onTap,
    this.caption,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final String? caption;
  final String value;
  final String? trailing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.black.withValues(alpha: 0.1),
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                SizedBox(width: 32, child: Center(child: leading)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w700, height: 1.2)),
                      if (caption != null)
                        Text(caption!,
                            style: AppFonts.style(fontSize: 14, color: AppColors.black.withValues(alpha: 0.6), height: 1.2)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      value.isEmpty ? '₹ —' : formatRupees(double.tryParse(value) ?? 0),
                      style: AppFonts.style(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: value.isEmpty ? AppColors.black.withValues(alpha: 0.3) : AppColors.primaryDark,
                      ),
                    ),
                    if (trailing != null)
                      Text(trailing!, style: AppFonts.style(fontSize: 14, color: AppColors.black.withValues(alpha: 0.6))),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.total, required this.balance});

  final double total;
  final double balance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TpColors.brandDeep,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(child: _Figure(label: l10n.wizTotal, value: formatRupees(total))),
          Container(width: 1, height: 48, color: AppColors.white.withValues(alpha: 0.25)),
          Expanded(
            child: _Figure(
              label: l10n.wizBalance,
              value: formatRupees(balance < 0 ? 0 : balance),
              accent: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.accent = false});

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppFonts.style(fontSize: 16, color: AppColors.white.withValues(alpha: 0.85))),
        Text(value,
            style: AppFonts.style(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: accent ? AppColors.secondaryLight : AppColors.white,
            )),
      ],
    );
  }
}
