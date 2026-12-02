import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../AppColors.dart';
import '../../../Core/Theme/tokens.dart';
import '../../../Core/Network/api_client.dart';
import '../../../Core/whatsapp.dart';
import '../../../l10n/app_localizations.dart';
import '../Data/Repository/OrderRepository.dart';
import '../NewOrder/inch_format.dart';
import '../NewOrder/widgets/number_pad.dart';
import '../order_status.dart';

/// What the one-tap button needs to know about an order.
class OrderStep {
  const OrderStep({
    required this.id,
    required this.number,
    required this.status,
    required this.balance,
    required this.customerName,
    required this.customerMobile,
  });

  final int id;
  final String number;
  final String status;
  final double balance;
  final String customerName;
  final String customerMobile;
}

String _rupees(double v) => NumberFormat.decimalPattern('en_IN').format(v.round());

/// Moves an order one step on (New → Stitching → Ready → Delivered).
///
/// Handing over asks how much money was taken, starting at what's owed.
/// After a change a message says what happened, with "Undo" or, once it's
/// ready, "Tell on WhatsApp". [onChanged] runs after every change, so the
/// screen can reload. Returns false when nothing changed.
Future<bool> moveOrderOn(BuildContext context, OrderStep order, {required VoidCallback onChanged}) async {
  final l10n = AppLocalizations.of(context)!;
  final next = OrderStatusWords.next(order.status);
  if (next == null) return false;
  // Taken now: the card that was tapped can vanish once its status changes.
  final messenger = ScaffoldMessenger.of(context);
  final nextLabel = OrderStatusWords.label(context, next);

  double? amount;
  if (next == 'DELIVERED' && order.balance > 0) {
    amount = await showModalBottomSheet<double>(
      showDragHandle: false,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _HandOverSheet(owed: order.balance),
    );
    if (amount == null) return false; // closed without handing over
  }

  final repository = OrderRepository(ApiClient());
  try {
    await repository.updateOrderStatus(order.id, next, amount: amount != null && amount > 0 ? amount : null);
  } catch (_) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.statusUpdateFailed), backgroundColor: Colors.red.shade700),
    );
    return false;
  }
  HapticFeedback.mediumImpact();
  onChanged();

  final owedNow = order.balance - (amount ?? 0);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        content: Text(
          l10n.statusChangedTo(order.customerName, nextLabel),
          style: AppFonts.style(fontSize: 16, color: AppColors.white),
        ),
        action: switch (next) {
          'READY' => SnackBarAction(
              label: l10n.tellOnWhatsapp,
              onPressed: () => openWhatsApp(
                messenger.context,
                order.customerMobile,
                l10n.readyWhatsappMessage(order.customerName, order.number, _rupees(owedNow < 0 ? 0 : owedNow)),
              ),
            ),
          // Money taken at hand-over is a payment; that isn't undone by a tap.
          'DELIVERED' => null,
          _ => SnackBarAction(
              label: l10n.undo,
              onPressed: () async {
                try {
                  await repository.updateOrderStatus(order.id, order.status);
                  onChanged();
                } catch (_) {}
              },
            ),
        },
      ),
    );
  return true;
}

/// The big button for an order's next step, e.g. "तैयार हो गया".
class NextStepButton extends StatefulWidget {
  const NextStepButton({super.key, required this.order, required this.onChanged, this.compact = false});

  final OrderStep order;
  final VoidCallback onChanged;
  final bool compact;

  @override
  State<NextStepButton> createState() => _NextStepButtonState();
}

class _NextStepButtonState extends State<NextStepButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final status = widget.order.status;
    final next = OrderStatusWords.next(status);
    if (next == null) return const SizedBox.shrink();
    // Handing over closes the order and takes money: the one solid button.
    // The steps before it are a quiet tint, so a list of them doesn't shout.
    final handOver = next == 'DELIVERED';
    final background = handOver ? TpColors.brand : TpColors.brandTint;
    final foreground = handOver ? TpColors.onBrand : TpColors.brandDeep;

    return SizedBox(
      height: widget.compact ? 44 : 56,
      child: FilledButton.icon(
        onPressed: _busy
            ? null
            : () async {
                setState(() => _busy = true);
                await moveOrderOn(context, widget.order, onChanged: widget.onChanged);
                if (mounted) setState(() => _busy = false);
              },
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: Size(0, widget.compact ? 44 : 56),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: TpText.bodyStrong(color: foreground).copyWith(fontSize: widget.compact ? 16 : 17),
        ),
        icon: _busy
            ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: foreground))
            : Icon(OrderStatusWords.nextIcon(status), size: 20),
        label: Text(OrderStatusWords.nextLabel(context, status)),
      ),
    );
  }
}

/// How much was taken at hand-over, on the big keypad, starting at the
/// whole balance (the usual case: one tap on "दे दिया").
class _HandOverSheet extends StatefulWidget {
  const _HandOverSheet({required this.owed});

  final double owed;

  @override
  State<_HandOverSheet> createState() => _HandOverSheetState();
}

class _HandOverSheetState extends State<_HandOverSheet> {
  late String _typed = widget.owed.round().toString();
  bool _fresh = true; // the first key replaces the suggested amount

  void _press(String key) {
    setState(() {
      _typed = TypedNumber.press(_fresh && key != '⌫' ? '' : _typed, key);
      _fresh = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final amount = double.tryParse(_typed) ?? 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            children: [
              Text(l10n.handOverTitle, style: AppFonts.style(fontSize: 22, fontWeight: FontWeight.w700)),
              Text(l10n.handOverOwed(_rupees(widget.owed)),
                  style: AppFonts.style(fontSize: 16, color: AppColors.black.withValues(alpha: 0.6))),
              const SizedBox(height: 12),
              Text('₹${_typed.isEmpty ? '0' : _rupees(amount)}',
                  style: AppFonts.style(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
            ],
          ),
        ),
        NumberPad(onKey: _press),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 60,
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(amount),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              icon: const Icon(Icons.handshake_rounded),
              label: Text(l10n.handOverConfirm,
                  style: AppFonts.style(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.white)),
            ),
          ),
        ),
      ],
    );
  }
}
