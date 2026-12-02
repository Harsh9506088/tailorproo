import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../../AppColors.dart';
import '../../../../Core/Network/api_client.dart';
import '../../../../l10n/app_localizations.dart';
import '../../Data/Repository/OrderRepository.dart';
import '../../../../Core/Theme/tokens.dart';
import '../../../../Core/UI/garment_glyph.dart';
import '../garment_words.dart';
import '../inch_format.dart';
import '../new_order_draft.dart';
import '../widgets/number_pad.dart';

/// A customer's last measurements for one garment, and when they were taken.
class _LastTime {
  _LastTime(this.date, this.values);
  final DateTime? date;
  final Map<String, String> values;
}

/// Step 3: measurements, one garment at a time. Tap a measurement, type it
/// on the keypad (with ¼ ½ ¾), and "आगे" moves to the next one.
class MeasureStep extends StatefulWidget {
  const MeasureStep({super.key, required this.draft});

  final NewOrderDraft draft;

  @override
  State<MeasureStep> createState() => _MeasureStepState();
}

class _MeasureStepState extends State<MeasureStep> {
  static const double _rowHeight = 68;

  final _scroll = ScrollController();
  int _itemIndex = 0;
  int _fieldIndex = 0;

  /// What's on screen for each measurement ("38½"), keyed by garment|field.
  final Map<String, String> _typed = {};

  /// garmentTypeId → that customer's last measurements for it.
  final Map<int, _LastTime> _lastTime = {};

  @override
  void initState() {
    super.initState();
    _loadLastTime();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadLastTime() async {
    final customer = widget.draft.customer;
    if (customer == null) return;
    try {
      final history = await OrderRepository(ApiClient())
          .getMeasurementHistory(customerId: customer.id, limit: 20);
      // Newest order first: the first time we see a garment is its latest.
      for (final entry in history.history) {
        for (final item in entry.items) {
          if (_lastTime.containsKey(item.garmentTypeId) || item.measurements.isEmpty) continue;
          _lastTime[item.garmentTypeId] = _LastTime(
            DateTime.tryParse(entry.createdAt)?.toLocal(),
            {for (final m in item.measurements) m.fieldName: m.fieldValue},
          );
        }
      }
      if (mounted) setState(() {});
    } catch (_) {
      // No history is fine: the button just doesn't show.
    }
  }

  DraftItem get _item => widget.draft.items[_itemIndex];

  String _key(DraftItem item, String field) => '${item.garment.id}|$field';

  String _shown(DraftItem item, String field) => _typed.putIfAbsent(
        _key(item, field),
        () => InchFormat.show(item.measurements[field] ?? ''),
      );

  void _press(String key) {
    final fields = _item.fieldNames;
    if (fields.isEmpty) return;
    final field = fields[_fieldIndex];
    final typed = TypedNumber.press(_shown(_item, field), key);
    _typed[_key(_item, field)] = typed;
    widget.draft.setMeasurement(_item, field, TypedNumber.toStored(typed));
    setState(() {});
  }

  void _next() {
    final fields = _item.fieldNames;
    if (_fieldIndex < fields.length - 1) {
      _select(_fieldIndex + 1);
    } else if (_itemIndex < widget.draft.items.length - 1) {
      _openItem(_itemIndex + 1);
    }
  }

  void _select(int index) {
    setState(() => _fieldIndex = index);
    if (_scroll.hasClients) {
      final target = (index * _rowHeight - _rowHeight).clamp(0.0, _scroll.position.maxScrollExtent);
      _scroll.animateTo(target, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
    }
  }

  void _openItem(int index) {
    setState(() {
      _itemIndex = index;
      _fieldIndex = 0;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _useLastTime(_LastTime last) {
    final values = {
      for (final field in _item.fieldNames)
        if (last.values[field] != null) field: last.values[field]!,
    };
    widget.draft.fillMeasurements(_item, values);
    for (final field in _item.fieldNames) {
      _typed[_key(_item, field)] = InchFormat.show(values[field] ?? '');
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = widget.draft.items;
    final item = _item;
    final fields = item.fieldNames;
    final last = _lastTime[item.garment.id];
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Column(
      children: [
        if (items.length > 1)
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final active = i == _itemIndex;
                return ChoiceChip(
                  selected: active,
                  onSelected: (_) => _openItem(i),
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  avatar: GarmentGlyph(items[i].garment.name, size: 20, color: active ? TpColors.onBrand : TpColors.inkMuted),
                  label: Text(
                    '${GarmentWords.garment(context, items[i].garment.name)}'
                    '${items[i].measurements.isNotEmpty ? ' ✓' : ''}',
                    style: AppFonts.style(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: active ? AppColors.white : AppColors.black,
                    ),
                  ),
                );
              },
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              GarmentGlyph(item.garment.name, size: 30, color: TpColors.ink),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${GarmentWords.garment(context, item.garment.name)}${item.quantity > 1 ? ' × ${item.quantity}' : ''}',
                  style: AppFonts.style(fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        if (last != null && fields.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _useLastTime(last),
                icon: const Icon(Icons.history_rounded, size: 24),
                label: Text(
                  l10n.wizSameAsLastTime(
                    last.date == null ? '' : DateFormat('d MMM', locale).format(last.date!),
                  ),
                  style: AppFonts.style(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.secondaryDark,
                  backgroundColor: AppColors.secondaryLight.withValues(alpha: 0.12),
                  side: const BorderSide(color: AppColors.secondary, width: 1.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ),
        Expanded(
          child: fields.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l10n.wizNoMeasureFields,
                        textAlign: TextAlign.center, style: AppFonts.style(fontSize: 18)),
                  ),
                )
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  itemExtent: _rowHeight,
                  itemCount: fields.length,
                  itemBuilder: (_, i) => _FieldRow(
                    label: GarmentWords.field(context, fields[i]),
                    english: fields[i],
                    value: _shown(item, fields[i]),
                    selected: i == _fieldIndex,
                    onTap: () => _select(i),
                  ),
                ),
        ),
        if (fields.isNotEmpty)
          NumberPad(
            fractions: true,
            onKey: _press,
            actionLabel: l10n.wizNext,
            onAction: _next,
          ),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.label,
    required this.english,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String english;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.black.withValues(alpha: 0.1),
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w600, height: 1.15)),
                      if (label != english)
                        Text(english,
                            maxLines: 1,
                            style: AppFonts.style(
                                fontSize: 14, color: AppColors.black.withValues(alpha: 0.55), height: 1.15)),
                    ],
                  ),
                ),
                Text(
                  value.isEmpty ? '—' : value,
                  style: AppFonts.style(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: value.isEmpty ? AppColors.black.withValues(alpha: 0.3) : AppColors.primaryDark,
                  ),
                ),
                if (value.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 6),
                    child: Text('"', style: AppFonts.style(fontSize: 18, color: AppColors.black.withValues(alpha: 0.5))),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
