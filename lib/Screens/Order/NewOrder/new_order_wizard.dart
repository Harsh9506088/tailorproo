import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../AppColors.dart';
import '../../../Core/Theme/tokens.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Core/Network/api_client.dart';
import '../../../Widget/AppHeader.dart';
import '../../../l10n/app_localizations.dart';
import '../../Customer/Data/Models/CustomerModel.dart';
import '../Data/Models/OrderModel.dart';
import '../Data/Repository/OrderRepository.dart';
import 'new_order_draft.dart';
import 'steps/customer_step.dart';
import 'steps/delivery_step.dart';
import 'steps/design_step.dart';
import 'steps/garment_step.dart';
import 'steps/measure_step.dart';
import 'steps/money_step.dart';
import 'steps/review_step.dart';

enum _Step { customer, garment, measure, design, delivery, money, review }

/// A new order, one question per screen: who, what, measurements, design,
/// when, money, then a check and confirm. Pops with the created [OrderModel].
class NewOrderWizard extends StatefulWidget {
  const NewOrderWizard({super.key, this.customer});

  /// Opened from a customer's page: that customer is already chosen.
  final CustomerModel? customer;

  @override
  State<NewOrderWizard> createState() => _NewOrderWizardState();
}

class _NewOrderWizardState extends State<NewOrderWizard> {
  final _draft = NewOrderDraft();
  late final int _first = widget.customer == null ? 0 : 1;
  late int _index = _first;
  bool _submitting = false;
  OrderModel? _created;

  _Step get _step => _Step.values[_index];

  @override
  void initState() {
    super.initState();
    if (widget.customer != null) _draft.customer = widget.customer;
    _draft.addListener(_refresh);
  }

  @override
  void dispose() {
    _draft.removeListener(_refresh);
    _draft.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  String _title(AppLocalizations l10n, _Step step) => switch (step) {
        _Step.customer => l10n.wizStepCustomer,
        _Step.garment => l10n.wizStepGarment,
        _Step.measure => l10n.wizStepMeasure,
        _Step.design => l10n.wizStepDesign,
        _Step.delivery => l10n.wizStepDelivery,
        _Step.money => l10n.wizStepMoney,
        _Step.review => l10n.wizStepReview,
      };

  bool get _canContinue => switch (_step) {
        _Step.customer => _draft.customer != null,
        _Step.garment => _draft.items.isNotEmpty,
        _Step.measure || _Step.design => true,
        _Step.delivery => _draft.deliveryDate != null,
        _Step.money => _draft.allPriced && _draft.advanceValue <= _draft.total,
        _Step.review => !_submitting,
      };

  void _goNext() {
    FocusScope.of(context).unfocus();
    if (_step == _Step.review) {
      _submit();
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _index++);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final order = await OrderRepository(ApiClient()).createOrder(_draft.toRequest());
      HapticFeedback.mediumImpact();
      if (mounted) setState(() => _created = order);
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.failedToCreateOrder}: $e'), backgroundColor: Colors.red.shade700),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _back() async {
    FocusScope.of(context).unfocus();
    if (_created != null) {
      Navigator.of(context).pop(_created);
      return;
    }
    if (_index > _first) {
      setState(() => _index--);
      return;
    }
    if (_draft.isEmpty || await _confirmLeave()) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<bool> _confirmLeave() async {
    final l10n = AppLocalizations.of(context)!;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.wizLeaveTitle, style: AppFonts.style(fontSize: 22, fontWeight: FontWeight.w700)),
        content: Text(l10n.wizLeaveBody, style: AppFonts.style(fontSize: 17)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.wizStay, style: AppFonts.style(fontSize: 17, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.wizLeave,
                style: AppFonts.style(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.red.shade700)),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  Widget _body() => switch (_step) {
        _Step.customer => CustomerStep(draft: _draft, onPicked: _goNext),
        _Step.garment => GarmentStep(draft: _draft),
        _Step.measure => MeasureStep(draft: _draft),
        _Step.design => DesignStep(draft: _draft),
        _Step.delivery => DeliveryStep(draft: _draft),
        _Step.money => MoneyStep(draft: _draft),
        _Step.review => ReviewStep(
            draft: _draft,
            created: _created,
            onDone: () => Navigator.of(context).pop(_created),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sizes = AppSizes.of(context);
    final total = _Step.values.length - _first;
    final number = _index - _first + 1;
    final done = _created != null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            AppHeader(
              sizes: sizes,
              title: l10n.newOrderTitle,
              subtitle: done ? null : l10n.wizStepOf('$number', '$total'),
              bottomPadding: 16,
            ),
            if (!done) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: number / total),
                    duration: const Duration(milliseconds: 250),
                    builder: (_, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      color: AppColors.primary,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(_title(l10n, _step), style: AppFonts.style(fontSize: 26, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: KeyedSubtree(key: ValueKey('$_index-$done'), child: _body()),
              ),
            ),
            if (!done) _BottomBar(
              showBack: _index > _first,
              nextLabel: _step == _Step.review
                  ? l10n.wizConfirmOrder
                  : _step == _Step.design && _draft.photoPath == null && _draft.notes.trim().isEmpty
                      ? l10n.wizSkip
                      : l10n.wizNext,
              enabled: _canContinue,
              busy: _submitting,
              onBack: _back,
              onNext: _goNext,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.showBack,
    required this.nextLabel,
    required this.enabled,
    required this.busy,
    required this.onBack,
    required this.onNext,
  });

  final bool showBack;
  final String nextLabel;
  final bool enabled;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: TpColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (showBack) ...[
              SizedBox(
                height: 60,
                child: OutlinedButton.icon(
                  onPressed: busy ? null : onBack,
                  icon: const Icon(Icons.arrow_back_rounded, size: 24),
                  label: Text(l10n.wizBack, style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1.6),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: SizedBox(
                height: 60,
                child: FilledButton(
                  onPressed: enabled && !busy ? onNext : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: busy
                      ? const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 3))
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(nextLabel,
                                style: AppFonts.style(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.white)),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, color: AppColors.white, size: 26),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
