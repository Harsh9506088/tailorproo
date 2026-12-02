import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../AppColors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../Data/Models/OrderModel.dart';
import '../../../../Core/Theme/tokens.dart';
import '../../../../Core/UI/garment_glyph.dart';
import '../garment_words.dart';
import '../new_order_draft.dart';
import 'money_step.dart';

/// Step 7: everything on one card to check before confirming; once saved,
/// a big tick and a button to send the order to the customer on WhatsApp.
class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key, required this.draft, required this.created, required this.onDone});

  final NewOrderDraft draft;
  final OrderModel? created;
  final VoidCallback onDone;

  String _date(BuildContext context) => draft.deliveryDate == null
      ? ''
      : DateFormat.yMMMMEEEEd(Localizations.localeOf(context).toLanguageTag()).format(draft.deliveryDate!);

  Future<void> _sendWhatsapp(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final customer = draft.customer!;
    final message = l10n.wizWhatsappMessage(
      customer.name,
      created!.orderNumber,
      _date(context),
      _rupees(draft.total),
      _rupees(draft.advanceValue),
      _rupees(draft.balance < 0 ? 0 : draft.balance),
    );
    final digits = customer.mobileNumber.replaceAll(RegExp(r'\D'), '');
    final phone = digits.length == 10 ? '91$digits' : digits;
    final uri = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.wizWhatsappMissing)));
    }
  }

  static String _rupees(double v) => NumberFormat.decimalPattern('en_IN').format(v.round());

  @override
  Widget build(BuildContext context) {
    return created == null ? _summary(context) : _success(context);
  }

  Widget _success(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 450),
              curve: Curves.elasticOut,
              builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
              child: Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(color: Color(0xFF2E7D32), shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: AppColors.white, size: 80),
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.wizOrderSaved, style: AppFonts.style(fontSize: 28, fontWeight: FontWeight.w800)),
            Text(created!.orderNumber,
                style: AppFonts.style(fontSize: 18, color: AppColors.black.withValues(alpha: 0.6))),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: FilledButton.icon(
                onPressed: () => _sendWhatsapp(context),
                icon: const Icon(Icons.send_rounded, size: 26),
                label: Text(l10n.wizSendWhatsapp,
                    style: AppFonts.style(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.white)),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1FA855),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: onDone,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                child: Text(l10n.wizDone, style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final customer = draft.customer!;
    final muted = AppColors.black.withValues(alpha: 0.6);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        _Card(
          children: [
            Row(
              children: [
                const Icon(Icons.person_rounded, size: 30, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(customer.name, style: AppFonts.style(fontSize: 20, fontWeight: FontWeight.w700)),
                      Text(customer.mobileNumber, style: AppFonts.style(fontSize: 16, color: muted)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        _Card(
          children: [
            for (final item in draft.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    GarmentGlyph(item.garment.name, size: 28, color: TpColors.inkMuted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${GarmentWords.garment(context, item.garment.name)} × ${item.quantity}',
                              style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w700)),
                          Text('${item.measurements.length}/${item.fieldNames.length} ${l10n.wizStepMeasure}',
                              style: AppFonts.style(fontSize: 15, color: muted)),
                        ],
                      ),
                    ),
                    Text(formatRupees(item.lineTotal), style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
          ],
        ),
        _Card(
          children: [
            Row(
              children: [
                Icon(Icons.event_rounded, size: 28, color: draft.urgent ? Colors.red.shade600 : AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(l10n.wizDeliveryOn(_date(context)),
                      style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
                if (draft.urgent)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.red.shade600, borderRadius: BorderRadius.circular(20)),
                    child: Text(l10n.wizUrgent,
                        style: AppFonts.style(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.white)),
                  ),
              ],
            ),
            if (draft.photoPath != null || draft.notes.trim().isNotEmpty) ...[
              const Divider(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (draft.photoPath != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: draft.photoPath!.startsWith('http') ? Image.network(draft.photoPath!, width: 72, height: 72, fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(width: 72, height: 72, color: TpColors.sunk)) : Image.file(File(draft.photoPath!), width: 72, height: 72, fit: BoxFit.cover),
                      ),
                    ),
                  Expanded(
                    child: Text(draft.notes.trim().isEmpty ? '' : draft.notes.trim(),
                        style: AppFonts.style(fontSize: 16)),
                  ),
                ],
              ),
            ],
          ],
        ),
        _Card(
          children: [
            _Line(label: l10n.wizTotal, value: formatRupees(draft.total), bold: true),
            _Line(label: l10n.wizAdvance, value: formatRupees(draft.advanceValue)),
            const Divider(height: 20),
            _Line(
              label: l10n.wizBalance,
              value: formatRupees(draft.balance < 0 ? 0 : draft.balance),
              bold: true,
              big: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.08)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.bold = false, this.big = false});

  final String label;
  final String value;
  final bool bold;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppFonts.style(fontSize: big ? 20 : 18, fontWeight: bold ? FontWeight.w700 : FontWeight.w500))),
          Text(value,
              style: AppFonts.style(
                fontSize: big ? 26 : 19,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: big ? AppColors.primaryDark : AppColors.black,
              )),
        ],
      ),
    );
  }
}
