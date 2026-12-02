import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../../AppColors.dart';
import '../../../../l10n/app_localizations.dart';
import '../new_order_draft.dart';

/// Step 5: when to deliver. Quick choices for the usual gaps, a calendar for
/// anything else, and a big switch for urgent work.
class DeliveryStep extends StatelessWidget {
  const DeliveryStep({super.key, required this.draft});

  final NewOrderDraft draft;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _pickDate(BuildContext context) async {
    final today = _today();
    final picked = await showDatePicker(
      context: context,
      initialDate: draft.deliveryDate ?? today.add(const Duration(days: 7)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) draft.setDelivery(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = _today();
    final choices = <(String, int)>[
      (l10n.wizInDays('3'), 3),
      (l10n.wizInDays('5'), 5),
      (l10n.wizOneWeek, 7),
      (l10n.wizInWeeks('2'), 14),
    ];

    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final chosen = draft.deliveryDate;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
              decoration: BoxDecoration(
                color: chosen == null ? AppColors.surface : AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.event_rounded, size: 36,
                      color: chosen == null ? AppColors.black.withValues(alpha: 0.4) : AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      chosen == null ? l10n.selectDeliveryDateHint : DateFormat.yMMMMEEEEd(locale).format(chosen),
                      style: AppFonts.style(
                        fontSize: chosen == null ? 18 : 22,
                        fontWeight: FontWeight.w700,
                        color: chosen == null ? AppColors.black.withValues(alpha: 0.5) : AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.4,
              children: [
                for (final (label, days) in choices)
                  _Choice(
                    label: label,
                    selected: chosen == today.add(Duration(days: days)),
                    onTap: () => draft.setDelivery(today.add(Duration(days: days))),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 60,
              child: OutlinedButton.icon(
                onPressed: () => _pickDate(context),
                icon: const Icon(Icons.calendar_month_rounded, size: 26),
                label: Text(l10n.wizPickDate, style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Material(
              color: draft.urgent ? Colors.red.shade50 : AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: draft.urgent ? Colors.red.shade400 : Colors.transparent, width: 2),
              ),
              child: SwitchListTile(
                value: draft.urgent,
                onChanged: draft.setUrgent,
                activeThumbColor: Colors.red.shade600,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                secondary: Icon(Icons.bolt_rounded, size: 36, color: draft.urgent ? Colors.red.shade600 : AppColors.black.withValues(alpha: 0.5)),
                title: Text(l10n.wizUrgent, style: AppFonts.style(fontSize: 20, fontWeight: FontWeight.w700)),
                subtitle: Text(l10n.wizUrgentHint, style: AppFonts.style(fontSize: 15)),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? AppColors.primary : AppColors.black.withValues(alpha: 0.15), width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Center(
          child: Text(label,
              style: AppFonts.style(
                  fontSize: 20, fontWeight: FontWeight.w700, color: selected ? AppColors.white : AppColors.black)),
        ),
      ),
    );
  }
}
