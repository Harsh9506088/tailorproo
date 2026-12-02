import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';

import '../../../AppColors.dart';
import '../../../Core/Theme/tokens.dart';
import '../../../Core/UI/garment_glyph.dart';
import '../../../Core/UI/tp_widgets.dart';
import '../../Order/NewOrder/garment_words.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Widget/AppHeader.dart';
import '../../../Core/Network/api_client.dart';
import '../../../l10n/app_localizations.dart';

import '../Bloc/AddGarmentBloc.dart';
import '../Bloc/AddGarmentEvent.dart';
import '../Bloc/AddGarmentState.dart';
import '../Bloc/AddTemplateBloc.dart';
import '../Bloc/AddTemplateEvent.dart';
import '../Bloc/AddTemplateState.dart';
import '../Bloc/DeleteTemplateBloc.dart';
import '../Bloc/DeleteTemplateEvent.dart';
import '../Bloc/DeleteTemplateState.dart';
import '../Bloc/GarmentActionBloc.dart';
import '../Bloc/GarmentActionEvent.dart';
import '../Bloc/GarmentActionState.dart';
import '../Bloc/GarmentListBloc.dart';
import '../Bloc/GarmentListEvent.dart';
import '../Bloc/GarmentListState.dart';
import '../Data/Models/GarmentModel.dart';
import '../Data/Models/TemplateModel.dart';
import '../Data/Repository/GarmentRepository.dart';

class MeasurementScreen extends StatelessWidget {
  const MeasurementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => GarmentListBloc(GarmentRepository(ApiClient()))..add(const GarmentListRequested())),
        BlocProvider(create: (_) => AddGarmentBloc(GarmentRepository(ApiClient()))),
        BlocProvider(create: (_) => GarmentActionBloc(GarmentRepository(ApiClient()))),
        BlocProvider(create: (_) => AddTemplateBloc(GarmentRepository(ApiClient()))),
        BlocProvider(create: (_) => DeleteTemplateBloc(GarmentRepository(ApiClient()))),
      ],
      child: const _MeasurementScreenBody(),
    );
  }
}

class _MeasurementScreenBody extends StatefulWidget {
  const _MeasurementScreenBody();

  @override
  State<_MeasurementScreenBody> createState() => _MeasurementScreenBodyState();
}

class _MeasurementScreenBodyState extends State<_MeasurementScreenBody> {
  final ScrollController _scrollController = ScrollController();
  final Set<int> _expandedIds = {};

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      context.read<GarmentListBloc>().add(const GarmentListLoadMoreRequested());
    }
  }

  Future<void> _onRefresh() async {
    context.read<GarmentListBloc>().add(const GarmentListRequested());
    await Future.delayed(const Duration(milliseconds: 300));
  }

  void _toggleExpand(int id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  Future<void> _confirmDeleteTemplate(TemplateModel template, GarmentModel garment) async {
    final fieldLabel = template.fields.isNotEmpty ? template.fields.first.name : template.name;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          l10n.deleteFieldTitle,
          style: AppFonts.style(fontWeight: FontWeight.w700, color: AppColors.black),
        ),
        content: Text(
          l10n.deleteFieldConfirm(fieldLabel),
          style: AppFonts.style(color: AppColors.black.withValues(alpha: 0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel, style: AppFonts.style(color: AppColors.black.withValues(alpha: 0.6))),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.delete,
              style: AppFonts.style(color: Colors.red.shade600, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<DeleteTemplateBloc>().add(
        DeleteTemplateSubmitted(templateId: template.id, garmentTypeId: garment.id),
      );
    }
  }

  Future<void> _showAddTemplateSheet(GarmentModel garment) async {
    final sizes = AppSizes.of(context);

    // Reset any stale success/failure state from a previous submission
    // BEFORE opening the sheet — this is the key fix. Without this, if the
    // bloc's state was already `success` from the last time this sheet was
    // used, the BlocConsumer's very first build would immediately re-fire
    // the listener and pop the sheet before the user does anything.
    context.read<AddTemplateBloc>().add(const AddTemplateReset());

    final fieldNameController = TextEditingController();
    String selectedUnit = 'inch';

    String mapCategoryToGender(String category) {
      switch (category.toLowerCase()) {
        case 'men':
          return 'male';
        case 'women':
          return 'female';
        case 'kids':
          return 'kids';
        default:
          return 'unisex';
      }
    }

    final addTemplateBloc = context.read<AddTemplateBloc>();
    final garmentListBloc = context.read<GarmentListBloc>();

    await showModalBottomSheet<void>(
      showDragHandle: false,
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return BlocProvider.value(
          value: addTemplateBloc,
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return BlocConsumer<AddTemplateBloc, AddTemplateState>(
                listenWhen: (previous, current) =>
                    current.targetGarmentId == garment.id && current.status != previous.status,
                listener: (context, state) {
                  if (state.status == AddTemplateStatus.success && state.template != null) {
                    // Instant, synchronous UI patch — guaranteed to reflect
                    // immediately, no network wait involved.
                    garmentListBloc.add(
                      GarmentTemplateAddedLocally(garmentTypeId: garment.id, template: state.template!),
                    );

                    Navigator.of(context).pop();

                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.measurementFieldAddedSuccess),
                        backgroundColor: Colors.green.shade600,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );

                    // Background sync with backend so any other device's
                    // changes also merge in eventually — doesn't block UI.
                    garmentListBloc.add(const GarmentListRequested());
                  }
                  if (state.status == AddTemplateStatus.failure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.errorMessage ?? l10n.failedToAddMeasurementField),
                        backgroundColor: Colors.red.shade600,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  final isLoading = state.status == AddTemplateStatus.loading && state.targetGarmentId == garment.id;

                  return Padding(
                    padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                    child: Container(
                      padding: EdgeInsets.fromLTRB(sizes.horizontalPadding, 20, sizes.horizontalPadding, 24),
                      decoration: const BoxDecoration(
                        color: TpColors.paper,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(TpRadius.sheet)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: TpColors.lineStrong,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          SizedBox(height: sizes.cardSpacing),
                          Text(l10n.addMeasurementFieldTitle, style: TpText.heading()),
                          Text(
                            l10n.forGarmentLabel(garment.name),
                            style: AppFonts.style(
                              color: AppColors.black.withValues(alpha: 0.5),
                              fontSize: sizes.labelFontSize - 1,
                            ),
                          ),
                          SizedBox(height: sizes.cardSpacing * 1.3),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 3,
                                child: _SimpleField(
                                  controller: fieldNameController,
                                  hint: l10n.fieldNameHint,
                                  icon: Icons.straighten_rounded,
                                  autofocus: true,
                                ),
                              ),
                              SizedBox(width: sizes.cardSpacing * 0.6),
                              Expanded(
                                flex: 2,
                                child: Container(
                                  height: 56,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: TpColors.surface,
                                    borderRadius: BorderRadius.circular(TpRadius.control),
                                    border: Border.all(color: TpColors.line),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: selectedUnit,
                                      isExpanded: true,
                                      icon: Icon(Icons.arrow_drop_down_rounded, color: AppColors.primaryDark),
                                      style: AppFonts.style(color: AppColors.black, fontSize: sizes.labelFontSize),
                                      items: [
                                        DropdownMenuItem(value: 'inch', child: Text(l10n.unitInch)),
                                        DropdownMenuItem(value: 'cm', child: Text(l10n.unitCm)),
                                      ],
                                      onChanged: (value) {
                                        if (value != null) {
                                          setSheetState(() => selectedUnit = value);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: sizes.cardSpacing * 1.5),
                          _PrimaryButton(
                            label: l10n.saveMeasurementFieldButton,
                            sizes: sizes,
                            isLoading: isLoading,
                            onTap: isLoading
                                ? () {}
                                : () {
                                    final name = fieldNameController.text.trim();
                                    if (name.isEmpty) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(SnackBar(content: Text(l10n.errEnterFieldName)));
                                      return;
                                    }
                                    context.read<AddTemplateBloc>().add(
                                      AddTemplateSubmitted(
                                        garmentTypeId: garment.id,
                                        name: garment.name,
                                        description: 'Measurement template for ${garment.name}',
                                        gender: mapCategoryToGender(garment.category),
                                        fields: [
                                          TemplateFieldInput(
                                            name: name,
                                            unit: selectedUnit,
                                            fieldType: 'number',
                                            isRequired: true,
                                            sortOrder: 0,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                          ),
                          SizedBox(height: sizes.cardSpacing),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------
  // Shared Add/Edit sheet. Pass `editing` to pre-fill and submit a PUT.
  // ---------------------------------------------------------------------
  Future<void> _showGarmentFormSheet({GarmentModel? editing}) async {
    final sizes = AppSizes.of(context);
    final isEdit = editing != null;
    final nameController = TextEditingController(text: editing?.name ?? '');
    final descriptionController = TextEditingController(text: editing?.description ?? '');
    String selectedCategory = editing?.category ?? 'Men';

    final addGarmentBloc = context.read<AddGarmentBloc>();
    final garmentListBloc = context.read<GarmentListBloc>();
    final garmentActionBloc = context.read<GarmentActionBloc>();

    await showModalBottomSheet<void>(
      showDragHandle: false,
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: addGarmentBloc),
            BlocProvider.value(value: garmentListBloc),
            BlocProvider.value(value: garmentActionBloc),
          ],
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              // Listen to whichever bloc is relevant for this mode.
              return MultiBlocListener(
                listeners: [
                  BlocListener<AddGarmentBloc, AddGarmentState>(
                    listenWhen: (_, _) => !isEdit,
                    listener: (context, state) {
                      if (state.status == AddGarmentStatus.success) {
                        context.read<GarmentListBloc>().add(GarmentAddedLocally(state.garment));
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.categoryAddedSuccess(state.garment?.name ?? l10n.categoryLabel)),
                            backgroundColor: Colors.green.shade600,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                      if (state.status == AddGarmentStatus.failure) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.errorMessage ?? l10n.failedToAddCategory),
                            backgroundColor: Colors.red.shade600,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                  BlocListener<GarmentActionBloc, GarmentActionState>(
                    listenWhen: (_, current) =>
                        isEdit && current.type == GarmentActionType.edit && current.targetId == editing.id,
                    listener: (context, state) {
                      if (state.status == GarmentActionStatus.success && state.updatedGarment != null) {
                        context.read<GarmentListBloc>().add(GarmentUpdatedLocally(state.updatedGarment!));
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.categoryUpdatedSuccess(state.updatedGarment!.name)),
                            backgroundColor: Colors.green.shade600,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                      if (state.status == GarmentActionStatus.failure) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.errorMessage ?? l10n.failedToUpdateCategory),
                            backgroundColor: Colors.red.shade600,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                ],
                child: Builder(
                  builder: (context) {
                    final addState = context.watch<AddGarmentBloc>().state;
                    final actionState = context.watch<GarmentActionBloc>().state;

                    final isLoading = isEdit
                        ? (actionState.status == GarmentActionStatus.loading &&
                              actionState.type == GarmentActionType.edit &&
                              actionState.targetId == editing.id)
                        : addState.status == AddGarmentStatus.loading;

                    return Padding(
                      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                      child: Container(
                        padding: EdgeInsets.fromLTRB(sizes.horizontalPadding, 20, sizes.horizontalPadding, 24),
                        decoration: const BoxDecoration(
                          color: TpColors.paper,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(TpRadius.sheet)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 36,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: TpColors.lineStrong,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            SizedBox(height: sizes.cardSpacing),
                            Text(isEdit ? l10n.editCategoryTitle : l10n.newCategoryTitle, style: TpText.heading()),
                            SizedBox(height: sizes.cardSpacing),

                            _SimpleField(
                              controller: nameController,
                              hint: l10n.categoryNameHint,
                              icon: Icons.checkroom_rounded,
                              autofocus: true,
                            ),
                            SizedBox(height: sizes.cardSpacing),

                            _SimpleField(
                              controller: descriptionController,
                              hint: l10n.shortDescriptionOptionalHint,
                              icon: Icons.description_outlined,
                            ),
                            SizedBox(height: sizes.cardSpacing),

                            Text(
                              l10n.categoryLabel,
                              style: AppFonts.style(
                                color: AppColors.black.withValues(alpha: 0.6),
                                fontSize: sizes.labelFontSize - 1,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: sizes.cardSpacing * 0.5),
                            Wrap(
                              spacing: sizes.cardSpacing * 0.5,
                              children: [
                                for (final option in const ['Men', 'Women', 'Kids', 'Other'])
                                  ChoiceChip(
                                    label: Text(option),
                                    selected: selectedCategory == option,
                                    onSelected: (_) => setSheetState(() => selectedCategory = option),
                                  ),
                              ],
                            ),
                            SizedBox(height: sizes.cardSpacing * 1.3),

                            _PrimaryButton(
                              label: isEdit ? l10n.saveChanges : l10n.addCategoryButton,
                              sizes: sizes,
                              isLoading: isLoading,
                              onTap: isLoading
                                  ? () {}
                                  : () {
                                      final name = nameController.text.trim();
                                      if (name.isEmpty) return;

                                      if (isEdit) {
                                        context.read<GarmentActionBloc>().add(
                                          GarmentEditSubmitted(
                                            id: editing.id,
                                            name: name,
                                            description: descriptionController.text.trim(),
                                            category: selectedCategory,
                                          ),
                                        );
                                      } else {
                                        context.read<AddGarmentBloc>().add(
                                          AddGarmentSubmitted(
                                            name: name,
                                            description: descriptionController.text.trim(),
                                            category: selectedCategory,
                                          ),
                                        );
                                      }
                                    },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(GarmentModel garment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          l10n.deleteCategoryTitle,
          style: AppFonts.style(fontWeight: FontWeight.w700, color: AppColors.black),
        ),
        content: Text(
          l10n.deleteCategoryConfirm(garment.name),
          style: AppFonts.style(color: AppColors.black.withValues(alpha: 0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel, style: AppFonts.style(color: AppColors.black.withValues(alpha: 0.6))),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.delete,
              style: AppFonts.style(color: Colors.red.shade600, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<GarmentActionBloc>().add(GarmentDeleteSubmitted(garment.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final maxWidth = sizes.sizeClass == AppSizeClass.small ? double.infinity : 640.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: MultiBlocListener(
          listeners: [
            // Global listener: reflect delete success/failure + list sync.
            BlocListener<GarmentActionBloc, GarmentActionState>(
              listenWhen: (previous, current) =>
                  current.type == GarmentActionType.delete && current.status != previous.status,
              listener: (context, state) {
                if (state.status == GarmentActionStatus.success && state.targetId != null) {
                  context.read<GarmentListBloc>().add(GarmentRemovedLocally(state.targetId!));
                  setState(() => _expandedIds.remove(state.targetId));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.categoryDeletedSuccess),
                      backgroundColor: Colors.green.shade600,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
                if (state.status == GarmentActionStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage ?? l10n.failedToDeleteCategory),
                      backgroundColor: Colors.red.shade600,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            ),
            BlocListener<DeleteTemplateBloc, DeleteTemplateState>(
              listener: (context, state) {
                if (state.status == DeleteTemplateStatus.success &&
                    state.templateId != null &&
                    state.garmentTypeId != null) {
                  context.read<GarmentListBloc>().add(
                    GarmentTemplateRemovedLocally(garmentTypeId: state.garmentTypeId!, templateId: state.templateId!),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.measurementFieldDeletedSuccess),
                      backgroundColor: Colors.green.shade600,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
                if (state.status == DeleteTemplateStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage ?? l10n.failedToDeleteField),
                      backgroundColor: Colors.red.shade600,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            ),
          ],
          child: BlocConsumer<GarmentListBloc, GarmentListState>(
            listener: (context, state) {
              if (state.status == GarmentListStatus.failure && state.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage!),
                    backgroundColor: Colors.red.shade600,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            builder: (context, state) {
              return Column(
                children: [
                  AppHeader(
                    sizes: sizes,
                    title: l10n.measurementsTitle,
                    subtitle: l10n.categoriesCountSuffix(state.totalCount),
                  ),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      bottom: false,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxWidth),
                          child: _buildBody(context, state, sizes),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => _showGarmentFormSheet(),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.addCategoryButton),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, GarmentListState state, AppSizes sizes) {
    if (state.status == GarmentListStatus.loading && state.garments.isEmpty) {
      return const SingleChildScrollView(child: RowsSkeleton(rows: 6));
    }

    if (state.status == GarmentListStatus.failure && state.garments.isEmpty) {
      return Center(
        child: ErrorNote(
          message: state.errorMessage ?? l10n.failedToLoadCategories,
          retryLabel: l10n.retry,
          onRetry: () => context.read<GarmentListBloc>().add(const GarmentListRequested()),
        ),
      );
    }

    if (state.garments.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [EmptyNote(icon: Icons.checkroom_outlined, title: l10n.noCategoriesYet)],
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: TpSpace.xs, bottom: 96),
        itemCount: state.garments.length + (state.status == GarmentListStatus.loadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(indent: 72),
        itemBuilder: (context, index) {
          if (index >= state.garments.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                ),
              ),
            );
          }
          final garment = state.garments[index];
          return _CategoryCard(
            garment: garment,
            sizes: sizes,
            isExpanded: _expandedIds.contains(garment.id),
            onToggle: () => _toggleExpand(garment.id),
            onEdit: () => _showGarmentFormSheet(editing: garment),
            onDelete: () => _confirmDelete(garment),
            templates: garment.measurementTemplates,
            onAddTemplate: () => _showAddTemplateSheet(garment),
            onDeleteTemplate: (template) => _confirmDeleteTemplate(template, garment),
          );
        },
      ),
    );
  }
}

/// One garment the shop stitches, as a ruled row: its drawing, its name and
/// how many measurements it takes. Opened, it lists those measurements, each
/// removable, with a way to add one and to rename or delete the garment.
class _CategoryCard extends StatelessWidget {
  final GarmentModel garment;
  final AppSizes sizes;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final List<TemplateModel> templates;
  final VoidCallback onAddTemplate;
  final void Function(TemplateModel template) onDeleteTemplate;

  const _CategoryCard({
    required this.garment,
    required this.sizes,
    required this.isExpanded,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.templates,
    required this.onAddTemplate,
    required this.onDeleteTemplate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fields = [
      for (final t in templates)
        for (final f in t.fields) (template: t, field: f),
    ];
    final shownName = GarmentWords.garment(context, garment.name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.s, TpSpace.s, TpSpace.s),
            child: Row(
              children: [
                SizedBox(width: 40, child: GarmentGlyph(garment.name, size: 32, color: TpColors.ink)),
                const SizedBox(width: TpSpace.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(shownName, style: TpText.bodyStrong()),
                      Text(
                        [
                          if (shownName != garment.name) garment.name,
                          l10n.measurementCountLabel(fields.length),
                        ].join('  ·  '),
                        style: TpText.caption(color: fields.isEmpty ? TpColors.late : TpColors.inkMuted),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.keyboard_arrow_down_rounded, color: TpColors.inkFaint),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: !isExpanded
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(72, 0, TpSpace.m, TpSpace.m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (garment.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: TpSpace.xs),
                          child: Text(garment.description, style: TpText.body(color: TpColors.inkMuted)),
                        ),
                      Container(
                        decoration: BoxDecoration(
                          color: TpColors.surface,
                          borderRadius: BorderRadius.circular(TpRadius.control),
                          border: Border.all(color: TpColors.line),
                        ),
                        child: Column(
                          children: [
                            if (fields.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(TpSpace.m),
                                child: Text(l10n.noMeasurementFieldsYet, style: TpText.body(color: TpColors.inkMuted)),
                              ),
                            for (var i = 0; i < fields.length; i++) ...[
                              if (i > 0) const Divider(indent: TpSpace.m),
                              BlocBuilder<DeleteTemplateBloc, DeleteTemplateState>(
                                builder: (context, deleteState) {
                                  final busy =
                                      deleteState.status == DeleteTemplateStatus.loading &&
                                      deleteState.templateId == fields[i].template.id;
                                  return _FieldChip(
                                    label: GarmentWords.field(context, fields[i].field.name),
                                    unit: fields[i].field.unit,
                                    sizes: sizes,
                                    isLoading: busy,
                                    onDelete: busy ? () {} : () => onDeleteTemplate(fields[i].template),
                                  );
                                },
                              ),
                            ],
                            const Divider(height: 1),
                            InkWell(
                              onTap: onAddTemplate,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: TpSpace.m, vertical: TpSpace.s),
                                child: Row(
                                  children: [
                                    const Icon(Icons.add_rounded, color: TpColors.brand),
                                    const SizedBox(width: TpSpace.xs),
                                    Text(
                                      l10n.addMeasurementFieldTitle,
                                      style: TpText.bodyStrong(color: TpColors.brand),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: TpSpace.xs),
                      BlocBuilder<GarmentActionBloc, GarmentActionState>(
                        builder: (context, state) {
                          final busy = state.status == GarmentActionStatus.loading && state.targetId == garment.id;
                          if (busy) {
                            return const Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: EdgeInsets.all(TpSpace.s),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              ),
                            );
                          }
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: onEdit,
                                icon: const Icon(Icons.edit_outlined),
                                label: Text(l10n.editLabel),
                              ),
                              TextButton.icon(
                                onPressed: onDelete,
                                style: TextButton.styleFrom(foregroundColor: TpColors.late),
                                icon: const Icon(Icons.delete_outline_rounded),
                                label: Text(l10n.delete),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// A plain text field for the sheets on this screen.
class _SimpleField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool autofocus;

  const _SimpleField({required this.controller, required this.hint, required this.icon, this.autofocus = false});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      textInputAction: TextInputAction.done,
      style: TpText.body(),
      decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon)),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final AppSizes sizes;
  final bool isLoading;
  final VoidCallback onTap;

  const _PrimaryButton({required this.label, required this.sizes, required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onTap,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      child: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: TpColors.onBrand),
            )
          : Text(label),
    );
  }
}

/// One measurement a garment takes, as a row with its unit and a remove button.
class _FieldChip extends StatelessWidget {
  final String label;
  final String unit;
  final AppSizes sizes;
  final VoidCallback onDelete;
  final bool isLoading;

  const _FieldChip({
    required this.label,
    required this.unit,
    required this.sizes,
    required this.onDelete,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: TpSpace.m),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TpText.body())),
          Text(unit, style: TpText.caption(color: TpColors.inkFaint)),
          isLoading
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : IconButton(
                  onPressed: onDelete,
                  tooltip: AppLocalizations.of(context)!.delete,
                  icon: const Icon(Icons.close_rounded, color: TpColors.inkFaint),
                ),
        ],
      ),
    );
  }
}
