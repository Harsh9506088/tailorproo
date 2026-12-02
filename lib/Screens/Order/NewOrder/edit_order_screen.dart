import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../Constants/AppSizeClass.dart';
import '../../../Core/Network/api_client.dart';
import '../../../Core/Theme/tokens.dart';
import '../../../Core/UI/garment_glyph.dart';
import '../../../Core/UI/tp_widgets.dart';
import '../../../Widget/AppHeader.dart';
import '../../../l10n/app_localizations.dart';
import '../../Customer/Screens/CustomerListScreen.dart' show CustomerAvatar;
import '../../Garment/Data/Repository/GarmentRepository.dart';
import '../Data/Models/OrderModel.dart';
import '../Data/Repository/OrderRepository.dart';
import 'garment_words.dart';
import 'new_order_draft.dart';
import 'steps/customer_step.dart';
import 'steps/delivery_step.dart';
import 'steps/design_step.dart';
import 'steps/garment_step.dart';
import 'steps/measure_step.dart';
import 'steps/money_step.dart';

/// Changing an order: the order as a short list of what it's made of (who,
/// what, measurements, design, when, money). Each line opens the same
/// screen a new order uses for that question; one button saves it all.
/// Pops with `true` once saved.
class EditOrderScreen extends StatefulWidget {
  const EditOrderScreen({super.key, required this.order});

  final OrderDetailModel order;

  @override
  State<EditOrderScreen> createState() => _EditOrderScreenState();
}

enum _Part { customer, garments, measurements, design, delivery, money }

class _EditOrderScreenState extends State<EditOrderScreen> {
  NewOrderDraft? _draft;
  String _saved = '';
  bool _lostItem = false;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _draft?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final garments = await GarmentRepository(ApiClient()).getGarments(page: 1, limit: 100);
      final draft = NewOrderDraft.fromOrder(widget.order, garments.garments)..addListener(_refresh);
      if (!mounted) return;
      setState(() {
        _draft = draft;
        _saved = draft.signature;
        _lostItem = draft.items.length < widget.order.items.length;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  void _refresh() => setState(() {});

  bool get _changed => _draft != null && _draft!.signature != _saved;

  bool get _valid {
    final d = _draft;
    return d != null &&
        d.customer != null &&
        d.items.isNotEmpty &&
        d.deliveryDate != null &&
        d.allPriced &&
        d.advanceValue <= d.total;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await OrderRepository(ApiClient()).updateOrder(widget.order.id, _draft!.toRequest());
      HapticFeedback.mediumImpact();
      messenger.showSnackBar(SnackBar(content: Text(l10n.orderUpdatedSuccess(widget.order.orderNumber))));
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('${l10n.failedToUpdateOrder}: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _leave() async {
    if (!_changed) {
      Navigator.of(context).pop();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.editDiscardTitle),
        content: Text(l10n.editDiscardBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.wizStay)),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: TpColors.late),
            child: Text(l10n.wizLeave),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  String _title(AppLocalizations l10n, _Part part) => switch (part) {
        _Part.customer => l10n.wizStepCustomer,
        _Part.garments => l10n.wizStepGarment,
        _Part.measurements => l10n.wizStepMeasure,
        _Part.design => l10n.wizStepDesign,
        _Part.delivery => l10n.wizStepDelivery,
        _Part.money => l10n.wizStepMoney,
      };

  Future<void> _open(_Part part) async {
    final draft = _draft!;
    final l10n = AppLocalizations.of(context)!;
    HapticFeedback.selectionClick();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _PartPage(
          title: _title(l10n, part),
          showDone: part != _Part.customer,
          child: switch (part) {
            _Part.customer => CustomerStep(draft: draft, onPicked: () => Navigator.of(context).pop()),
            _Part.garments => GarmentStep(draft: draft),
            _Part.measurements => MeasureStep(draft: draft),
            _Part.design => DesignStep(draft: draft),
            _Part.delivery => DeliveryStep(draft: draft),
            _Part.money => MoneyStep(draft: draft),
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sizes = AppSizes.of(context);
    final draft = _draft;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: Column(
            children: [
              AppHeader(sizes: sizes, title: l10n.editOrderTitle, subtitle: widget.order.orderNumber),
              Expanded(
                child: _error != null
                    ? Center(child: ErrorNote(message: _error!, retryLabel: l10n.retry, onRetry: _load))
                    : draft == null
                        ? const SingleChildScrollView(child: RowsSkeleton(rows: 6))
                        : ListView(
                            padding: const EdgeInsets.only(top: TpSpace.xs, bottom: TpSpace.l),
                            children: [
                              if (_lostItem)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(TpSpace.gutter, 0, TpSpace.gutter, TpSpace.s),
                                  child: Text(l10n.editGarmentGone, style: TpText.body(color: TpColors.late)),
                                ),
                              GroupedRows(
                                children: [
                                  for (final part in _Part.values)
                                    _PartRow(
                                      label: _title(l10n, part),
                                      onTap: () => _open(part),
                                      child: _summary(context, part, draft),
                                    ),
                                ],
                              ),
                            ],
                          ),
              ),
              if (draft != null)
                Container(
                  decoration: const BoxDecoration(
                    color: TpColors.paper,
                    border: Border(top: BorderSide(color: TpColors.line)),
                  ),
                  padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.s, TpSpace.m, TpSpace.s),
                  child: SafeArea(
                    top: false,
                    child: FilledButton(
                      onPressed: _changed && _valid && !_saving ? _save : null,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                      child: _saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.4, color: TpColors.onBrand),
                            )
                          : Text(l10n.saveChanges),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// What each part of the order holds now, in a line or two.
  Widget _summary(BuildContext context, _Part part, NewOrderDraft d) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final missing = TpText.bodyStrong(color: TpColors.late);
    final strong = TpText.bodyStrong();

    switch (part) {
      case _Part.customer:
        final c = d.customer;
        if (c == null) return Text('—', style: missing);
        return Row(
          children: [
            CustomerAvatar(name: c.name, size: 32),
            const SizedBox(width: TpSpace.xs),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: c.name, style: strong),
                    TextSpan(
                      text: '  ${c.mobileNumber}',
                      style: TpText.figure(size: 15, weight: FontWeight.w500, color: TpColors.inkMuted),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      case _Part.garments:
        if (d.items.isEmpty) return Text('—', style: missing);
        return Wrap(
          spacing: TpSpace.s,
          runSpacing: TpSpace.xxs,
          children: [
            for (final i in d.items)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GarmentGlyph(i.garment.name, size: 22, color: TpColors.ink),
                  const SizedBox(width: 4),
                  Text('${GarmentWords.garment(context, i.garment.name)} ×${i.quantity}', style: strong),
                ],
              ),
          ],
        );
      case _Part.measurements:
        final total = d.items.fold<int>(0, (n, i) => n + i.fieldNames.length);
        final done = d.items.fold<int>(0, (n, i) => n + i.fieldNames.where((f) => i.measurements[f] != null).length);
        return Text(
          l10n.editMeasuredCount('$done', '$total'),
          style: done < total ? TpText.bodyStrong(color: TpColors.inkMuted) : strong,
        );
      case _Part.design:
        final photo = d.photoPath;
        final notes = d.notes.trim();
        if (photo == null && notes.isEmpty) return Text(l10n.editNoDesign, style: TpText.body(color: TpColors.inkMuted));
        return Row(
          children: [
            if (photo != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: photo.startsWith('http')
                    ? Image.network(photo, width: 40, height: 40, fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(width: 40, height: 40))
                    : Image.file(File(photo), width: 40, height: 40, fit: BoxFit.cover),
              ),
              const SizedBox(width: TpSpace.xs),
            ],
            Expanded(
              child: Text(
                notes.isEmpty ? l10n.editPhotoAttached : notes,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TpText.body(),
              ),
            ),
          ],
        );
      case _Part.delivery:
        final date = d.deliveryDate;
        if (date == null) return Text('—', style: missing);
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(text: DateFormat.yMMMMEEEEd(locale).format(date), style: strong),
              if (d.urgent) TextSpan(text: '  ·  ${l10n.wizUrgent}', style: TpText.bodyStrong(color: TpColors.late)),
            ],
          ),
        );
      case _Part.money:
        if (!d.allPriced) return Text(l10n.editPriceMissing, style: missing);
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(text: formatRupees(d.total), style: TpText.figure(size: 17, weight: FontWeight.w700)),
              TextSpan(text: '  ${l10n.wizAdvance} ', style: TpText.caption(color: TpColors.inkMuted)),
              TextSpan(
                text: formatRupees(d.advanceValue),
                style: TpText.figure(size: 15, weight: FontWeight.w600, color: TpColors.inkMuted),
              ),
              TextSpan(text: '  ${l10n.wizBalance} ', style: TpText.caption(color: TpColors.inkMuted)),
              TextSpan(
                text: formatRupees(d.balance < 0 ? 0 : d.balance),
                style: TpText.figure(size: 15, weight: FontWeight.w700, color: TpColors.brass),
              ),
            ],
          ),
        );
    }
  }
}

/// One part of the order: its name small above, what it holds below, and
/// an arrow to change it.
class _PartRow extends StatelessWidget {
  const _PartRow({required this.label, required this.child, required this.onTap});

  final String label;
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.s, TpSpace.s, TpSpace.s),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TpText.caption(color: TpColors.inkMuted)),
                  const SizedBox(height: 2),
                  child,
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: TpColors.inkFaint),
          ],
        ),
      ),
    );
  }
}

/// One step of the new-order flow on its own page, with "Done" to go back.
class _PartPage extends StatelessWidget {
  const _PartPage({required this.title, required this.child, this.showDone = true});

  final String title;
  final Widget child;
  final bool showDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Column(
        children: [
          AppHeader(sizes: AppSizes.of(context), title: title),
          Expanded(child: child),
          if (showDone)
            Container(
              decoration: const BoxDecoration(
                color: TpColors.paper,
                border: Border(top: BorderSide(color: TpColors.line)),
              ),
              padding: const EdgeInsets.fromLTRB(TpSpace.m, TpSpace.s, TpSpace.m, TpSpace.s),
              child: SafeArea(
                top: false,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  child: Text(l10n.wizDone),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
