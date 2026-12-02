import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../AppColors.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Widget/AppHeader.dart';
import '../../../core/network/api_client.dart';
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
        BlocProvider(
          create: (_) =>
              GarmentListBloc(GarmentRepository(ApiClient()))
                ..add(const GarmentListRequested()),
        ),
        BlocProvider(
          create: (_) => AddGarmentBloc(GarmentRepository(ApiClient())),
        ),
        BlocProvider(
          create: (_) => GarmentActionBloc(GarmentRepository(ApiClient())),
        ),
        BlocProvider(
          create: (_) => AddTemplateBloc(GarmentRepository(ApiClient())),
        ),
        BlocProvider(
          create: (_) => DeleteTemplateBloc(GarmentRepository(ApiClient())),
        ),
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

  Future<void> _confirmDeleteTemplate(
    TemplateModel template,
    GarmentModel garment,
  ) async {
    final fieldLabel = template.fields.isNotEmpty
        ? template.fields.first.name
        : template.name;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          l10n.deleteFieldTitle,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        content: Text(
          l10n.deleteFieldConfirm(fieldLabel),
          style: GoogleFonts.inter(
            color: AppColors.black.withValues(alpha: 0.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: GoogleFonts.inter(
                color: AppColors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.delete,
              style: GoogleFonts.inter(
                color: Colors.red.shade600,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<DeleteTemplateBloc>().add(
        DeleteTemplateSubmitted(
          templateId: template.id,
          garmentTypeId: garment.id,
        ),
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
                    current.targetGarmentId == garment.id &&
                    current.status != previous.status,
                listener: (context, state) {
                  if (state.status == AddTemplateStatus.success &&
                      state.template != null) {
                    // Instant, synchronous UI patch — guaranteed to reflect
                    // immediately, no network wait involved.
                    garmentListBloc.add(
                      GarmentTemplateAddedLocally(
                        garmentTypeId: garment.id,
                        template: state.template!,
                      ),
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
                        content: Text(
                          state.errorMessage ??
                              l10n.failedToAddMeasurementField,
                        ),
                        backgroundColor: Colors.red.shade600,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  final isLoading =
                      state.status == AddTemplateStatus.loading &&
                      state.targetGarmentId == garment.id;

                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        sizes.horizontalPadding,
                        20,
                        sizes.horizontalPadding,
                        24,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(28),
                          topRight: Radius.circular(28),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 44,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.black.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          SizedBox(height: sizes.cardSpacing),
                          Text(
                            l10n.addMeasurementFieldTitle,
                            style: GoogleFonts.inter(
                              color: AppColors.black,
                              fontSize: sizes.titleFontSize - 2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l10n.forGarmentLabel(garment.name),
                            style: GoogleFonts.inter(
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
                                  height: 50,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.black.withValues(
                                        alpha: 0.08,
                                      ),
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: selectedUnit,
                                      isExpanded: true,
                                      icon: Icon(
                                        Icons.arrow_drop_down_rounded,
                                        color: AppColors.primaryDark,
                                      ),
                                      style: GoogleFonts.inter(
                                        color: AppColors.black,
                                        fontSize: sizes.labelFontSize,
                                      ),
                                      items: [
                                        DropdownMenuItem(
                                          value: 'inch',
                                          child: Text(l10n.unitInch),
                                        ),
                                        DropdownMenuItem(
                                          value: 'cm',
                                          child: Text(l10n.unitCm),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        if (value != null) {
                                          setSheetState(
                                            () => selectedUnit = value,
                                          );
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
                                    final name = fieldNameController.text
                                        .trim();
                                    if (name.isEmpty) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(l10n.errEnterFieldName),
                                        ),
                                      );
                                      return;
                                    }
                                    context.read<AddTemplateBloc>().add(
                                      AddTemplateSubmitted(
                                        garmentTypeId: garment.id,
                                        name: garment.name,
                                        description:
                                            'Measurement template for ${garment.name}',
                                        gender: mapCategoryToGender(
                                          garment.category,
                                        ),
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
    final descriptionController = TextEditingController(
      text: editing?.description ?? '',
    );
    String selectedCategory = editing?.category ?? 'Men';

    final addGarmentBloc = context.read<AddGarmentBloc>();
    final garmentListBloc = context.read<GarmentListBloc>();
    final garmentActionBloc = context.read<GarmentActionBloc>();

    await showModalBottomSheet<void>(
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
                        context.read<GarmentListBloc>().add(
                          GarmentAddedLocally(state.garment),
                        );
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.categoryAddedSuccess(
                                state.garment?.name ?? l10n.categoryLabel,
                              ),
                            ),
                            backgroundColor: Colors.green.shade600,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                      if (state.status == AddGarmentStatus.failure) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              state.errorMessage ?? l10n.failedToAddCategory,
                            ),
                            backgroundColor: Colors.red.shade600,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                  BlocListener<GarmentActionBloc, GarmentActionState>(
                    listenWhen: (_, current) =>
                        isEdit &&
                        current.type == GarmentActionType.edit &&
                        current.targetId == editing.id,
                    listener: (context, state) {
                      if (state.status == GarmentActionStatus.success &&
                          state.updatedGarment != null) {
                        context.read<GarmentListBloc>().add(
                          GarmentUpdatedLocally(state.updatedGarment!),
                        );
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.categoryUpdatedSuccess(
                                state.updatedGarment!.name,
                              ),
                            ),
                            backgroundColor: Colors.green.shade600,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                      if (state.status == GarmentActionStatus.failure) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              state.errorMessage ?? l10n.failedToUpdateCategory,
                            ),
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
                    final actionState = context
                        .watch<GarmentActionBloc>()
                        .state;

                    final isLoading = isEdit
                        ? (actionState.status == GarmentActionStatus.loading &&
                              actionState.type == GarmentActionType.edit &&
                              actionState.targetId == editing.id)
                        : addState.status == AddGarmentStatus.loading;

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: Container(
                        padding: EdgeInsets.fromLTRB(
                          sizes.horizontalPadding,
                          20,
                          sizes.horizontalPadding,
                          24,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(28),
                            topRight: Radius.circular(28),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 44,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: AppColors.black.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            SizedBox(height: sizes.cardSpacing),
                            Text(
                              isEdit
                                  ? l10n.editCategoryTitle
                                  : l10n.newCategoryTitle,
                              style: GoogleFonts.inter(
                                color: AppColors.black,
                                fontSize: sizes.titleFontSize - 2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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
                              style: GoogleFonts.inter(
                                color: AppColors.black.withValues(alpha: 0.6),
                                fontSize: sizes.labelFontSize - 1,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: sizes.cardSpacing * 0.5),
                            Wrap(
                              spacing: sizes.cardSpacing * 0.5,
                              children: [
                                for (final option in const [
                                  'Men',
                                  'Women',
                                  'Kids',
                                  'Other',
                                ])
                                  ChoiceChip(
                                    label: Text(option),
                                    selected: selectedCategory == option,
                                    checkmarkColor: AppColors.white,
                                    selectedColor: AppColors.primary,

                                    labelStyle: GoogleFonts.inter(
                                      color: selectedCategory == option
                                          ? AppColors.white
                                          : AppColors.black.withValues(
                                              alpha: 0.6,
                                            ),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    backgroundColor: AppColors.surface,
                                    onSelected: (_) => setSheetState(
                                      () => selectedCategory = option,
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: sizes.cardSpacing * 1.3),

                            _PrimaryButton(
                              label: isEdit
                                  ? l10n.saveChanges
                                  : l10n.addCategoryButton,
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
                                            description: descriptionController
                                                .text
                                                .trim(),
                                            category: selectedCategory,
                                          ),
                                        );
                                      } else {
                                        context.read<AddGarmentBloc>().add(
                                          AddGarmentSubmitted(
                                            name: name,
                                            description: descriptionController
                                                .text
                                                .trim(),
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
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          l10n.deleteCategoryTitle,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        content: Text(
          l10n.deleteCategoryConfirm(garment.name),
          style: GoogleFonts.inter(
            color: AppColors.black.withValues(alpha: 0.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: GoogleFonts.inter(
                color: AppColors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.delete,
              style: GoogleFonts.inter(
                color: Colors.red.shade600,
                fontWeight: FontWeight.w700,
              ),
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
    final maxWidth = sizes.sizeClass == AppSizeClass.small
        ? double.infinity
        : 640.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: MultiBlocListener(
          listeners: [
            // Global listener: reflect delete success/failure + list sync.
            BlocListener<GarmentActionBloc, GarmentActionState>(
              listenWhen: (previous, current) =>
                  current.type == GarmentActionType.delete &&
                  current.status != previous.status,
              listener: (context, state) {
                if (state.status == GarmentActionStatus.success &&
                    state.targetId != null) {
                  context.read<GarmentListBloc>().add(
                    GarmentRemovedLocally(state.targetId!),
                  );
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
                      content: Text(
                        state.errorMessage ?? l10n.failedToDeleteCategory,
                      ),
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
                    GarmentTemplateRemovedLocally(
                      garmentTypeId: state.garmentTypeId!,
                      templateId: state.templateId!,
                    ),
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
                      content: Text(
                        state.errorMessage ?? l10n.failedToDeleteField,
                      ),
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
              if (state.status == GarmentListStatus.failure &&
                  state.errorMessage != null) {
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
                    trailingIcon: Icons.straighten_rounded,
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
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.black,
          heroTag: null,
          elevation: 4,
          onPressed: () => _showGarmentFormSheet(),
          icon: Icon(
            Icons.add_rounded,
            color: AppColors.white,
            size: sizes.iconSize * 0.55,
          ),
          label: Text(
            l10n.addCategoryButton,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    GarmentListState state,
    AppSizes sizes,
  ) {
    if (state.status == GarmentListStatus.loading && state.garments.isEmpty) {
      return const Center(
        child: SpinKitWave(color: AppColors.primary, size: 36),
      );
    }

    if (state.status == GarmentListStatus.failure && state.garments.isEmpty) {
      return _ErrorState(
        message: state.errorMessage ?? l10n.failedToLoadCategories,
        onRetry: () =>
            context.read<GarmentListBloc>().add(const GarmentListRequested()),
      );
    }

    if (state.garments.isEmpty) {
      return _EmptyState(sizes: sizes);
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _onRefresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          sizes.horizontalPadding,
          sizes.cardSpacing * 1.3,
          sizes.horizontalPadding,
          sizes.cardSpacing * 6,
        ),
        itemCount:
            state.garments.length +
            (state.status == GarmentListStatus.loadingMore ? 1 : 0),
        separatorBuilder: (_, _) => SizedBox(height: sizes.cardSpacing * 0.7),
        itemBuilder: (context, index) {
          if (index >= state.garments.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SpinKitWave(color: AppColors.primary, size: 24),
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
            onDeleteTemplate: (template) =>
                _confirmDeleteTemplate(template, garment),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One category card — now with edit/delete actions in the expanded footer.
// ---------------------------------------------------------------------------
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
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.checkroom_rounded,
                        color: AppColors.primaryDark,
                        size: sizes.iconSize * 0.55,
                      ),
                    ),
                    SizedBox(width: sizes.cardSpacing),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            garment.name,
                            style: GoogleFonts.inter(
                              color: AppColors.black,
                              fontSize: sizes.labelFontSize + 2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            garment.category,
                            style: GoogleFonts.inter(
                              color: AppColors.black.withValues(alpha: 0.5),
                              fontSize: sizes.labelFontSize - 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primaryDark,
                        size: sizes.iconSize * 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: isExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: EdgeInsets.fromLTRB(
                sizes.cardSpacing,
                0,
                sizes.cardSpacing,
                sizes.cardSpacing,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 1,
                    color: AppColors.black.withValues(alpha: 0.06),
                  ),
                  SizedBox(height: sizes.cardSpacing * 0.8),
                  Text(
                    garment.description.isNotEmpty
                        ? garment.description
                        : l10n.noDescriptionAdded,
                    style: GoogleFonts.inter(
                      color: AppColors.black.withValues(alpha: 0.6),
                      fontSize: sizes.labelFontSize - 1,
                    ),
                  ),
                  SizedBox(height: sizes.cardSpacing),

                  // --- Measurement Fields section (flat, combined row) ---
                  Text(
                    l10n.measurementFieldsLabel,
                    style: GoogleFonts.inter(
                      color: AppColors.black,
                      fontSize: sizes.labelFontSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: sizes.cardSpacing * 0.6),
                  if (templates.isEmpty ||
                      templates.every((t) => t.fields.isEmpty))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        l10n.noMeasurementFieldsYet,
                        style: GoogleFonts.inter(
                          color: AppColors.black.withValues(alpha: 0.4),
                          fontSize: sizes.labelFontSize - 1,
                        ),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final template in templates)
                          for (final field in template.fields)
                            BlocBuilder<
                              DeleteTemplateBloc,
                              DeleteTemplateState
                            >(
                              builder: (context, deleteState) {
                                final isDeleting =
                                    deleteState.status ==
                                        DeleteTemplateStatus.loading &&
                                    deleteState.templateId == template.id;

                                return _FieldChip(
                                  label: '${field.name} (${field.unit})',
                                  sizes: sizes,
                                  isLoading: isDeleting,
                                  onDelete: isDeleting
                                      ? () {}
                                      : () => onDeleteTemplate(template),
                                );
                              },
                            ),
                      ],
                    ),
                  SizedBox(height: sizes.cardSpacing),
                  _OutlinedAddButton(
                    label: l10n.addMeasurementFieldTitle,
                    sizes: sizes,
                    onTap: onAddTemplate,
                  ),
                  SizedBox(height: sizes.cardSpacing),

                  BlocBuilder<GarmentActionBloc, GarmentActionState>(
                    builder: (context, state) {
                      final isBusy =
                          state.status == GarmentActionStatus.loading &&
                          state.targetId == garment.id;

                      if (isBusy) {
                        return const Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: SpinKitWave(
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                        );
                      }

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: onEdit,
                            icon: Icon(
                              Icons.edit_rounded,
                              size: sizes.iconSize * 0.4,
                              color: AppColors.primaryDark,
                            ),
                            label: Text(
                              l10n.editLabel,
                              style: GoogleFonts.inter(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                                fontSize: sizes.labelFontSize - 1,
                              ),
                            ),
                          ),
                          SizedBox(width: sizes.cardSpacing * 0.4),
                          TextButton.icon(
                            onPressed: onDelete,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: sizes.iconSize * 0.4,
                              color: Colors.red.shade600,
                            ),
                            label: Text(
                              l10n.delete,
                              style: GoogleFonts.inter(
                                color: Colors.red.shade600,
                                fontWeight: FontWeight.w600,
                                fontSize: sizes.labelFontSize - 1,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dashed-style outlined button for "Add Measurement Template".
// ---------------------------------------------------------------------------
class _OutlinedAddButton extends StatelessWidget {
  final String label;
  final AppSizes sizes;
  final VoidCallback onTap;

  const _OutlinedAddButton({
    required this.label,
    required this.sizes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.6),
              width: 1.2,
            ),
            color: AppColors.primary.withValues(alpha: 0.06),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_rounded,
                color: AppColors.primaryDark,
                size: sizes.iconSize * 0.45,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: AppColors.primaryDark,
                  fontSize: sizes.labelFontSize - 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small shared input used inline in the Add/Edit sheet.
// ---------------------------------------------------------------------------
class _SimpleField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool autofocus;

  const _SimpleField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.08)),
      ),
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        textInputAction: TextInputAction.done,
        style: GoogleFonts.inter(
          color: AppColors.black,
          fontSize: sizes.labelFontSize + 1,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(
            color: AppColors.black.withValues(alpha: 0.35),
            fontSize: sizes.labelFontSize + 1,
          ),
          prefixIcon: Icon(
            icon,
            color: AppColors.primaryDark,
            size: sizes.iconSize * 0.45,
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 4,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small solid gold button — used inside the Add/Edit bottom sheet.
// ---------------------------------------------------------------------------
class _PrimaryButton extends StatelessWidget {
  final String label;
  final AppSizes sizes;
  final bool isLoading;
  final VoidCallback onTap;

  const _PrimaryButton({
    required this.label,
    required this.sizes,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: isLoading ? null : onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: SpinKitWave(color: AppColors.white, size: 18),
                  )
                : Text(
                    label,
                    style: GoogleFonts.inter(
                      color: AppColors.white,
                      fontSize: sizes.labelFontSize + 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _FieldChip extends StatelessWidget {
  final String label;
  final AppSizes sizes;
  final VoidCallback onDelete;
  final bool isLoading;

  const _FieldChip({
    required this.label,
    required this.sizes,
    required this.onDelete,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 6, top: 6, bottom: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: AppColors.black,
              fontSize: sizes.labelFontSize - 1,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          isLoading
              ? const Padding(
                  padding: EdgeInsets.all(4),
                  child: SizedBox(
                    width: 14,
                    height: 14,
                    child: SpinKitWave(color: AppColors.primary, size: 14),
                  ),
                )
              : InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: onDelete,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: sizes.labelFontSize + 2,
                      color: AppColors.black.withValues(alpha: 0.4),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Error state.
// ---------------------------------------------------------------------------
class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 48,
              color: AppColors.black.withValues(alpha: 0.25),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: AppColors.black.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onRetry,
              child: Text(
                l10n.retry,
                style: GoogleFonts.inter(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty state.
// ---------------------------------------------------------------------------
class _EmptyState extends StatelessWidget {
  final AppSizes sizes;

  const _EmptyState({required this.sizes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: sizes.horizontalPadding,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.straighten_rounded,
                      size: sizes.iconSize * 2,
                      color: AppColors.black.withValues(alpha: 0.2),
                    ),
                    SizedBox(height: sizes.cardSpacing),
                    Text(
                      l10n.noCategoriesYet,
                      style: GoogleFonts.inter(
                        color: AppColors.black.withValues(alpha: 0.5),
                        fontSize: sizes.labelFontSize + 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
