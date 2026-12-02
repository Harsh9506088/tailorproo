import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../../AppColors.dart';
import '../../../../Core/Network/api_client.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../Customer/Data/Models/CustomerModel.dart';
import '../../../Customer/Data/Repository/CustomerRepository.dart';
import '../new_order_draft.dart';

/// Step 1: find the customer by name or phone, or add them with just a
/// name and a number. Picking one moves straight on to the next step.
class CustomerStep extends StatefulWidget {
  const CustomerStep({super.key, required this.draft, required this.onPicked});

  final NewOrderDraft draft;
  final VoidCallback onPicked;

  @override
  State<CustomerStep> createState() => _CustomerStepState();
}

class _CustomerStepState extends State<CustomerStep> {
  final _repository = CustomerRepository(ApiClient());
  final _search = TextEditingController();
  Timer? _debounce;
  List<CustomerModel> _results = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _repository.getCustomers(page: 1, limit: 30, search: query);
      if (!mounted || query != _search.text.trim()) return;
      setState(() => _results = response.customers);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _load(value.trim()));
  }

  void _pick(CustomerModel customer) {
    widget.draft.setCustomer(customer);
    widget.onPicked();
  }

  Future<void> _addNew() async {
    final typed = _search.text.trim();
    final isNumber = RegExp(r'^\d+$').hasMatch(typed);
    final created = await showModalBottomSheet<CustomerModel>(
      showDragHandle: false,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _NewCustomerSheet(
        repository: _repository,
        initialName: isNumber ? '' : typed,
        initialMobile: isNumber ? typed : '',
      ),
    );
    if (created != null) _pick(created);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = widget.draft.customer;

    return Column(
      children: [
        if (selected != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: _CustomerTile(customer: selected, selected: true, onTap: widget.onPicked),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _search,
            onChanged: _onSearchChanged,
            style: AppFonts.style(fontSize: 18),
            decoration: InputDecoration(
              hintText: l10n.wizSearchCustomer,
              hintStyle: AppFonts.style(fontSize: 17, color: AppColors.black.withValues(alpha: 0.5)),
              prefixIcon: const Icon(Icons.search_rounded, size: 28),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton.icon(
              onPressed: _addNew,
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 26),
              label: Text(l10n.wizNewCustomer, style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: _buildResults(l10n)),
      ],
    );
  }

  Widget _buildResults(AppLocalizations l10n) {
    if (_loading && _results.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_error != null && _results.isEmpty) {
      return _Message(text: _error!, action: l10n.retry, onAction: () => _load(_search.text.trim()));
    }
    if (_results.isEmpty) {
      return _Message(text: l10n.wizNoCustomersMatch);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: _results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _CustomerTile(
        customer: _results[i],
        selected: _results[i].id == widget.draft.customer?.id,
        onTap: () => _pick(_results[i]),
      ),
    );
  }
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({required this.customer, required this.selected, required this.onTap});

  final CustomerModel customer;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final initial = customer.name.trim().isEmpty ? '?' : customer.name.trim()[0].toUpperCase();
    return Material(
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
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                child: Text(initial,
                    style: AppFonts.style(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.style(fontSize: 19, fontWeight: FontWeight.w700)),
                    Text(customer.mobileNumber,
                        style: AppFonts.style(fontSize: 17, color: AppColors.black.withValues(alpha: 0.65))),
                  ],
                ),
              ),
              Icon(selected ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                  color: AppColors.primary, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center, style: AppFonts.style(fontSize: 17)),
            if (action != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onAction, child: Text(action!, style: AppFonts.style(fontSize: 17))),
            ],
          ],
        ),
      ),
    );
  }
}

/// Just a name and a phone number: everything else can wait.
class _NewCustomerSheet extends StatefulWidget {
  const _NewCustomerSheet({
    required this.repository,
    required this.initialName,
    required this.initialMobile,
  });

  final CustomerRepository repository;
  final String initialName;
  final String initialMobile;

  @override
  State<_NewCustomerSheet> createState() => _NewCustomerSheetState();
}

class _NewCustomerSheetState extends State<_NewCustomerSheet> {
  late final _name = TextEditingController(text: widget.initialName);
  late final _mobile = TextEditingController(text: widget.initialMobile);
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final customer = await widget.repository.addCustomer(
        AddCustomerRequest(name: _name.text.trim(), mobileNumber: _mobile.text.trim(), address: ''),
      );
      if (mounted) Navigator.of(context).pop(customer);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: AppFonts.style(fontSize: 17),
        prefixIcon: Icon(icon, size: 26),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.wizNewCustomer, style: AppFonts.style(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              autofocus: widget.initialName.isEmpty,
              textCapitalization: TextCapitalization.words,
              style: AppFonts.style(fontSize: 18),
              decoration: _decoration(l10n.nameLabel, Icons.person_outline_rounded),
              validator: (v) => (v ?? '').trim().length < 2 ? l10n.errEnterName : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _mobile,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
              style: AppFonts.style(fontSize: 18),
              decoration: _decoration(l10n.mobileNumberLabel, Icons.phone_outlined),
              validator: (v) => RegExp(r'^[6-9]\d{9}$').hasMatch((v ?? '').trim()) ? null : l10n.errValidMobile,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _saving
                    ? const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 3))
                    : Text(l10n.wizSaveAndContinue, style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
