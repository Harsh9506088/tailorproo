import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../../AppColors.dart';
import '../../../../Core/Theme/tokens.dart';
import '../../../../Core/UI/garment_glyph.dart';
import '../../../../Core/Network/api_client.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../Garment/Data/Models/GarmentModel.dart';
import '../../../Garment/Data/Repository/GarmentRepository.dart';
import '../garment_words.dart';
import '../new_order_draft.dart';

/// Step 2: a grid of garment pictures. Tap one to add it; + and − change
/// how many pieces.
class GarmentStep extends StatefulWidget {
  const GarmentStep({super.key, required this.draft});

  final NewOrderDraft draft;

  @override
  State<GarmentStep> createState() => _GarmentStepState();
}

class _GarmentStepState extends State<GarmentStep> {
  final _repository = GarmentRepository(ApiClient());
  List<GarmentModel> _garments = [];
  bool _loading = true;
  bool _addingStarters = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _repository.getGarments(page: 1, limit: 100);
      if (mounted) setState(() => _garments = response.garments);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addStarters() async {
    setState(() => _addingStarters = true);
    try {
      await _repository.addStarterGarments();
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _addingStarters = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center, style: AppFonts.style(fontSize: 17)),
            TextButton(onPressed: _load, child: Text(l10n.retry, style: AppFonts.style(fontSize: 17))),
          ],
        ),
      );
    }
    if (_garments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GarmentGlyph('', size: 56, strokeWidth: 2, color: TpColors.inkFaint),
              const SizedBox(height: 12),
              Text(l10n.wizNoGarments, style: AppFonts.style(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: _addingStarters ? null : _addStarters,
                  icon: _addingStarters
                      ? const SizedBox(
                          width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.white))
                      : const Icon(Icons.add_rounded, size: 26),
                  label: Text(l10n.wizAddStarterGarments,
                      style: AppFonts.style(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.white)),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListenableBuilder(
      listenable: widget.draft,
      builder: (context, _) => CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(l10n.wizPickGarments,
                  style: AppFonts.style(fontSize: 16, color: AppColors.black.withValues(alpha: 0.7))),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisExtent: 172,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: _garments.length,
              itemBuilder: (_, i) => _GarmentCard(
                garment: _garments[i],
                quantity: widget.draft.quantityOf(_garments[i]),
                onAdd: () => widget.draft.addPiece(_garments[i]),
                onRemove: () => widget.draft.removePiece(_garments[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GarmentCard extends StatelessWidget {
  const _GarmentCard({
    required this.garment,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  final GarmentModel garment;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final picked = quantity > 0;
    final localName = GarmentWords.garment(context, garment.name);
    final showEnglish = localName != garment.name;

    return Material(
      color: picked ? TpColors.brandTint : TpColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: picked ? TpColors.brand : TpColors.line, width: picked ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        onTap: () {
          HapticFeedback.lightImpact();
          onAdd();
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Center(
                      child: GarmentGlyph(
                        garment.name,
                        size: 52,
                        strokeWidth: 2,
                        color: picked ? TpColors.brandDeep : TpColors.ink,
                      ),
                    ),
                    if (picked)
                      const Positioned(
                        top: 0,
                        right: 0,
                        child: Icon(Icons.check_circle_rounded, color: TpColors.brand, size: 24),
                      ),
                  ],
                ),
              ),
              Text(localName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TpText.bodyStrong()),
              if (showEnglish)
                Text(garment.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TpText.caption()),
              const SizedBox(height: 6),
              SizedBox(
                height: 40,
                child: picked
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _RoundButton(icon: Icons.remove_rounded, onTap: onRemove),
                          SizedBox(
                            width: 44,
                            child: Text('$quantity', textAlign: TextAlign.center, style: TpText.figure(size: 22)),
                          ),
                          _RoundButton(icon: Icons.add_rounded, onTap: onAdd),
                        ],
                      )
                    : const Icon(Icons.add_rounded, color: TpColors.brand, size: 28),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: SizedBox(width: 40, height: 40, child: Icon(icon, color: AppColors.white, size: 24)),
      ),
    );
  }
}
