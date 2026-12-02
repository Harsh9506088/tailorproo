import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:tailorproo/Screens/Customer/Bloc/CustomerListBloc.dart';
import 'package:tailorproo/Screens/Customer/Data/Repository/CustomerRepository.dart';

import '../AppColors.dart';
import '../Constants/AppSizeClass.dart';
import '../Constants/GarmentColors.dart';
import '../Widget/AppHeader.dart';
import '../Widget/AppTextField.dart';
import '../Core/Network/api_client.dart';
import '../l10n/app_localizations.dart';
import 'Customer/Bloc/AddCustomerBloc.dart';
import 'Customer/Bloc/AddCustomerEvent.dart';
import 'Customer/Bloc/AddCustomerState.dart';
import 'Customer/Bloc/CustomerListEvent.dart';
import 'Customer/Bloc/CustomerListState.dart';
import 'Customer/Data/Models/CustomerModel.dart';

import 'Garment/Bloc/AddGarmentBloc.dart';
import 'Garment/Bloc/AddGarmentEvent.dart';
import 'Garment/Bloc/AddGarmentState.dart';
import 'Garment/Bloc/AddTemplateBloc.dart';
import 'Garment/Bloc/AddTemplateEvent.dart';
import 'Garment/Bloc/AddTemplateState.dart';
import 'Garment/Bloc/GarmentListBloc.dart';
import 'Garment/Bloc/GarmentListEvent.dart';
import 'Garment/Bloc/GarmentListState.dart';
import 'Garment/Data/Models/GarmentModel.dart';
import 'Garment/Data/Models/TemplateModel.dart';
import 'Garment/Data/Repository/GarmentRepository.dart';
import 'Order/Bloc/CreateOrderBloc.dart';
import 'Order/Bloc/CreateOrderEvent.dart';
import 'Order/Bloc/CreateOrderState.dart';
import 'Order/Bloc/UpdateOrderBloc.dart';
import 'Order/Bloc/UpdateOrderEvent.dart';
import 'Order/Bloc/UpdateOrderState.dart';
import 'Order/Data/Models/OrderModel.dart';
import 'Order/Data/Repository/OrderRepository.dart';

// ---------------------------------------------------------------------------
// Create Order Screen
//
// Flow:
//  1. Customer — if opened from the Customer screen, that customer comes
//     pre-selected & locked in. Otherwise the tailor picks one from a
//     search sheet, or adds a brand-new customer right from there.
//  2. Category — driven by live /garments data. Multiple categories can be
//     selected at once, each with its own quantity. Every selected
//     category gets its own measurement card, pulling field names from
//     that garment's measurementTemplates. New categories and new
//     measurement fields can be added right from this screen via real API
//     calls (POST /garments, POST /templates).
//  3. Order details — reference photo, style choices (collar/sleeve/fit),
//     delivery date, total amount, advance amount, notes.
//
// Fully responsive: single column on phones, capped + centered on
// tablet/desktop (same pattern as MeasurementScreen).
// ---------------------------------------------------------------------------

// A garment category the tailor has added to this order, along with how
// many pieces are needed (e.g. Shirt x2).
class _SelectedOrderItem {
  final GarmentModel garment;
  int quantity;
  bool isFetchingHistory = false;
  final TextEditingController unitPriceController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  _SelectedOrderItem({required this.garment, this.quantity = 1});

  List<String> get measurementFieldNames {
    final seen = <String>{};
    final names = <String>[];
    for (final template in garment.measurementTemplates) {
      for (final field in template.fields) {
        if (seen.add(field.name)) names.add(field.name);
      }
    }
    return names;
  }

  void dispose() {
    unitPriceController.dispose();
    descriptionController.dispose();
  }
}

class CreateOrderScreen extends StatelessWidget {
  final CustomerModel? customer;
  final OrderDetailModel? existingOrder; // NEW — pass to open in edit mode

  const CreateOrderScreen({super.key, this.customer, this.existingOrder});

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
          create: (_) => AddTemplateBloc(GarmentRepository(ApiClient())),
        ),
        BlocProvider(
          create: (_) => CreateOrderBloc(OrderRepository(ApiClient())),
        ),
        BlocProvider(
          create: (_) => UpdateOrderBloc(OrderRepository(ApiClient())),
        ),
        // NEW
      ],
      child: _CreateOrderScreenBody(
        customer: customer,
        existingOrder: existingOrder,
      ),
    );
  }
}

class _CreateOrderScreenBody extends StatefulWidget {
  final CustomerModel? customer;
  final OrderDetailModel? existingOrder;

  const _CreateOrderScreenBody({this.customer, this.existingOrder});

  bool get isEditMode => existingOrder != null;

  @override
  State<_CreateOrderScreenBody> createState() => _CreateOrderScreenBodyState();
}

class _CreateOrderScreenBodyState extends State<_CreateOrderScreenBody> {
  CustomerModel? _selectedCustomer;
  final List<_SelectedOrderItem> _selectedItems = [];
  final Map<String, TextEditingController> _measurementControllers = {};
  List<OrderItemDetail>? _pendingPrefillItems;
  bool _prefillApplied = false;
  String? _referenceImagePath;
  DateTime? _deliveryDate;
  late final OrderRepository _orderRepository = OrderRepository(ApiClient());
  final _totalAmountController = TextEditingController();
  final _advanceController = TextEditingController();
  final _discountController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedPriority = 'NORMAL';

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  // 🎤 Speech-to-text
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechEnabled = false;
  bool _isListening = false;
  String _notesTextBeforeListening = '';

  void _recalculateTotal() {
    double sum = 0;
    for (final item in _selectedItems) {
      final price = double.tryParse(item.unitPriceController.text.trim()) ?? 0;
      sum += price * item.quantity;
    }
    final formatted = sum == sum.roundToDouble()
        ? sum.toStringAsFixed(0)
        : sum.toStringAsFixed(2);

    if (_totalAmountController.text != formatted) {
      _totalAmountController.text = formatted;
    }
  }

  // Naya item add hote hi uske unitPriceController pe listener lagata hai,
  // taaki jab bhi user price type kare, total turant recalculate ho.
  void _attachUnitPriceListener(_SelectedOrderItem item) {
    item.unitPriceController.addListener(_recalculateTotal);
  }

  // Style choices tailors commonly ask about — extend this list freely.
  /* final Map<String, List<String>> _styleOptions = const {
    'Collar Type': ['Classic', 'Mandarin', 'Spread', 'Button-down'],
    'Sleeve': ['Full', 'Half', 'Sleeveless'],
    'Fit': ['Slim', 'Regular', 'Loose'],
  };
  final Map<String, String> _selectedStyles = {};*/

  @override
  void initState() {
    super.initState();

    final order = widget.existingOrder;

    if (order != null) {
      // Edit mode: prefill everything from the existing order.
      _selectedPriority = order.priority;
      _totalAmountController.text = order.totalAmount;
      _advanceController.text = order.advanceAmount;
      _discountController.text = order.discountAmount;
      _notesController.text = order.notes ?? '';
      if (order.deliveryDate.isNotEmpty) {
        _deliveryDate = DateTime.tryParse(order.deliveryDate)?.toLocal();
      }
      if (order.customer != null) {
        // Build a minimal CustomerModel from the order's embedded summary —
        // enough for display; full profile isn't needed here.
        _selectedCustomer = CustomerModel(
          id: order.customer!.id,
          shopId: 0,
          name: order.customer!.name,
          mobileNumber: order.customer!.mobileNumber,
          email: null,
          address: '',
          city: null,
          state: null,
          pincode: null,
          notes: null,
          image: null,
          createdAt: '',
          updatedAt: '',
        );
      }

      // Items + measurements are prefilled once garments load — see the
      // BlocListener added in build() below, since we need GarmentModel
      // objects (not just IDs) to build _SelectedOrderItem.
      _pendingPrefillItems = order.items;
    } else {
      _selectedCustomer = widget.customer;
    }
  }

  Future<void> _initSpeech() async {
    _speechEnabled = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _isListening = false);
        }
      },
      onError: (error) {
        if (mounted) setState(() => _isListening = false);
      },
    );
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _speech.stop();
    _totalAmountController.dispose();
    _advanceController.dispose();
    _notesController.dispose();
    for (final c in _measurementControllers.values) {
      c.dispose();
    }
    for (final item in _selectedItems) {
      item.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(int garmentId, String field) {
    final key = '$garmentId|$field';
    return _measurementControllers.putIfAbsent(
      key,
      () => TextEditingController(),
    );
  }

  Future<void> _fetchMeasurementHistory(_SelectedOrderItem item) async {
    final customer = _selectedCustomer;
    if (customer == null) return;

    final liveGarments = context.read<GarmentListBloc>().state.garments;
    final liveGarment = liveGarments.firstWhere(
      (g) => g.id == item.garment.id,
      orElse: () => item.garment,
    );
    if (liveGarment.measurementTemplates.isEmpty) return;
    final templateId = liveGarment.measurementTemplates.first.id;

    if (mounted) setState(() => item.isFetchingHistory = true);

    try {
      final result = await _orderRepository.getMeasurementHistory(
        customerId: customer.id,
        templateId: templateId,
        limit: 5,
      );

      // The item may have been removed from the order while this request
      // was in flight (e.g. tailor tapped the category off again) — bail
      // out quietly instead of touching disposed controllers.
      if (!mounted || !_selectedItems.contains(item)) return;

      MeasurementHistoryItem? matched;
      for (final i
          in result.latest?.items ?? const <MeasurementHistoryItem>[]) {
        if (i.garmentTypeId == liveGarment.id) {
          matched = i;
          break;
        }
      }

      if (matched != null) {
        setState(() {
          for (final m in matched!.measurements) {
            final controller = _controllerFor(liveGarment.id, m.fieldName);
            if (controller.text.trim().isEmpty) {
              controller.text = m.fieldValue;
            }
          }
        });
      }
    } catch (_) {
      // Silent by design — no history for a new customer/garment
      // combination is completely normal, not something to alert on.
    } finally {
      if (mounted && _selectedItems.contains(item)) {
        setState(() => item.isFetchingHistory = false);
      }
    }
  }

  void _toggleListening() async {
    // Start the recogniser on the first tap, not when the screen opens:
    // initialising it binds Android's speech service and asks for the mic,
    // which froze the order screens on open.
    if (!_speechEnabled) await _initSpeech();
    if (!mounted) return;
    if (!_speechEnabled) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.speechNotAvailable)));
      return;
    }

    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    } else {
      // Snapshot of whatever was already typed — new speech gets appended
      // to this, not to whatever partial result was last shown.
      _notesTextBeforeListening = _notesController.text;
      setState(() => _isListening = true);
      await _speech.listen(
        onResult: (result) {
          setState(() {
            // result.recognizedWords is the FULL text for this listening
            // session so far (not just the newest word), so we replace —
            // never append — on top of the pre-session snapshot.
            final newWords = result.recognizedWords;
            _notesController.text = _notesTextBeforeListening.isEmpty
                ? newWords
                : '$_notesTextBeforeListening $newWords';
            _notesController.selection = TextSelection.fromPosition(
              TextPosition(offset: _notesController.text.length),
            );
          });
        },
        localeId: 'en_IN',
      );
    }
  }

  // Toggle a garment category in/out of the order. Adding starts it at qty 1.
  void _toggleCategory(GarmentModel garment) {
    setState(() {
      final existingIndex = _selectedItems.indexWhere(
        (item) => item.garment.id == garment.id,
      );
      if (existingIndex != -1) {
        _selectedItems[existingIndex].unitPriceController.removeListener(
          _recalculateTotal,
        );
        _selectedItems.removeAt(existingIndex);
      } else {
        final newItem = _SelectedOrderItem(garment: garment);
        _attachUnitPriceListener(newItem);
        _selectedItems.add(newItem);
        _fetchMeasurementHistory(newItem);
      }
      _recalculateTotal();
    });
  }

  void _changeQuantity(_SelectedOrderItem item, int delta) {
    setState(() {
      item.quantity = (item.quantity + delta).clamp(1, 99);
      _recalculateTotal();
    });
  }

  void _removeSelectedItem(_SelectedOrderItem item) {
    item.unitPriceController.removeListener(_recalculateTotal);
    item.dispose();
    setState(() {
      _selectedItems.remove(item);
      _recalculateTotal();
    });
  }

  Future<void> _pickDeliveryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate ?? DateTime.now().add(const Duration(days: 3)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.black,
              onSurface: AppColors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _deliveryDate = picked);
  }

  Future<void> _pickReferenceImage() async {
    // Let the tailor choose Camera or Gallery via a small bottom sheet.
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.photo_camera_rounded,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(
                    l10n.takePhotoOption,
                    style: AppFonts.style(fontWeight: FontWeight.w600),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_rounded,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(
                    l10n.chooseFromGalleryOption,
                    style: AppFonts.style(fontWeight: FontWeight.w600),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return;

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (pickedFile != null && mounted) {
        setState(() => _referenceImagePath = pickedFile.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.failedToPickImage(e.toString())),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _openCustomerPicker() async {
    final picked = await showCustomerPicker(context);
    if (picked != null) {
      setState(() => _selectedCustomer = picked);
      for (final item in _selectedItems) {
        _fetchMeasurementHistory(item);
      }
    }
  }

  Future<CustomerModel?> showCustomerPicker(BuildContext context) {
    final sizes = AppSizes.of(context);
    final searchController = TextEditingController();

    return showModalBottomSheet<CustomerModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  CustomerListBloc(CustomerRepository(ApiClient()))
                    ..add(const CustomerListRequested()),
            ),
            BlocProvider(
              create: (_) => AddCustomerBloc(CustomerRepository(ApiClient())),
            ),
          ],
          child: CustomerPickerSheet(
            sizes: sizes,
            searchController: searchController,
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------
  // Add Category sheet — real POST /garments call. On success, the new
  // garment is added straight into the order.
  // ---------------------------------------------------------------------
  Future<void> _showAddCategorySheet() async {
    final sizes = AppSizes.of(context);
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedCategoryType = 'Men';

    final addGarmentBloc = context.read<AddGarmentBloc>();
    final garmentListBloc = context.read<GarmentListBloc>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return BlocProvider.value(
          value: addGarmentBloc,
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return BlocConsumer<AddGarmentBloc, AddGarmentState>(
                listener: (context, state) {
                  if (state.status == AddGarmentStatus.success &&
                      state.garment != null) {
                    garmentListBloc.add(GarmentAddedLocally(state.garment));
                    Navigator.of(context).pop();
                    setState(() {
                      final newItem = _SelectedOrderItem(
                        garment: state.garment!,
                      );
                      _attachUnitPriceListener(newItem);
                      _selectedItems.add(newItem);
                      _recalculateTotal();
                    });
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          l10n.categoryAddedSuccess(state.garment!.name),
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
                builder: (context, state) {
                  final isLoading = state.status == AddGarmentStatus.loading;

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
                            l10n.newCategoryTitle,
                            style: AppFonts.style(
                              color: AppColors.black,
                              fontSize: sizes.titleFontSize - 2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: sizes.cardSpacing),
                          _SheetSearchField(
                            controller: nameController,
                            hint: l10n.categoryNameHint,
                            autofocus: true,
                            onChanged: (_) {},
                          ),
                          SizedBox(height: sizes.cardSpacing),
                          _SheetSearchField(
                            controller: descriptionController,
                            hint: l10n.shortDescriptionOptionalHint,
                            onChanged: (_) {},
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
                              for (final option in const [
                                'Men',
                                'Women',
                                'Kids',
                                'Other',
                              ])
                                ChoiceChip(
                                  label: Text(option),
                                  selected: selectedCategoryType == option,
                                  checkmarkColor: AppColors.white,
                                  selectedColor: AppColors.primary,
                                  labelStyle: AppFonts.style(
                                    color: selectedCategoryType == option
                                        ? AppColors.white
                                        : AppColors.black.withValues(
                                            alpha: 0.6,
                                          ),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  backgroundColor: AppColors.surface,
                                  onSelected: (_) => setSheetState(
                                    () => selectedCategoryType = option,
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: sizes.cardSpacing * 1.3),
                          _PrimaryButton(
                            label: l10n.addCategoryButton,
                            sizes: sizes,
                            isLoading: isLoading,
                            onTap: isLoading
                                ? () {}
                                : () {
                                    final name = nameController.text.trim();
                                    if (name.isEmpty) return;
                                    context.read<AddGarmentBloc>().add(
                                      AddGarmentSubmitted(
                                        name: name,
                                        description: descriptionController.text
                                            .trim(),
                                        category: selectedCategoryType,
                                      ),
                                    );
                                  },
                          ),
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
  // Add Measurement Field sheet for a given garment — real POST /templates
  // call. On success, the garment list refreshes so the new field shows up.
  // ---------------------------------------------------------------------
  Future<void> _showAddFieldSheet(GarmentModel garment) async {
    final sizes = AppSizes.of(context);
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
                listenWhen: (_, current) =>
                    current.targetGarmentId == garment.id,
                listener: (context, state) {
                  if (state.status == AddTemplateStatus.success &&
                      state.template != null) {
                    // Instant, optimistic patch — no need to wait for a re-fetch.
                    garmentListBloc.add(
                      GarmentTemplateAddedLocally(
                        garmentTypeId: garment.id,
                        template: state.template!,
                      ),
                    );
                    garmentListBloc.add(const GarmentListRequested());
                    Navigator.of(context).pop();

                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.measurementFieldAddedSuccess),
                        backgroundColor: Colors.green.shade600,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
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
                            style: AppFonts.style(
                              color: AppColors.black,
                              fontSize: sizes.titleFontSize - 2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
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
                                child: _SheetSearchField(
                                  controller: fieldNameController,
                                  hint: l10n.fieldNameHint,
                                  autofocus: true,
                                  onChanged: (_) {},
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
                                    color: AppColors.surface,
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
                                      style: AppFonts.style(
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

  void _createOrder() {
    FocusScope.of(context).unfocus();

    if (_selectedCustomer == null) {
      _showValidationError(l10n.errSelectCustomer);
      return;
    }
    if (_selectedItems.isEmpty) {
      _showValidationError(l10n.errAddGarmentCategory);
      return;
    }
    if (_deliveryDate == null) {
      _showValidationError(l10n.errSelectDeliveryDate);
      return;
    }
    if (_totalAmountController.text.trim().isEmpty ||
        double.tryParse(_totalAmountController.text.trim()) == null) {
      _showValidationError(l10n.errValidTotalAmount);
      return;
    }

    // IMPORTANT: item.garment can be a stale snapshot (e.g. taken before a
    // template was added on this same screen). Always resolve against the
    // latest GarmentListBloc state before validating / building the payload.
    final liveGarments = context.read<GarmentListBloc>().state.garments;
    GarmentModel liveGarmentFor(GarmentModel fallback) {
      return liveGarments.firstWhere(
        (g) => g.id == fallback.id,
        orElse: () => fallback,
      );
    }

    List<String> fieldNamesFor(GarmentModel garment) {
      final seen = <String>{};
      final names = <String>[];
      for (final template in garment.measurementTemplates) {
        for (final field in template.fields) {
          if (seen.add(field.name)) names.add(field.name);
        }
      }
      return names;
    }

    for (final item in _selectedItems) {
      final liveGarment = liveGarmentFor(item.garment);
      if (liveGarment.measurementTemplates.isEmpty) {
        _showValidationError(l10n.errNoMeasurementTemplate(liveGarment.name));
        return;
      }
      final unitPrice = double.tryParse(item.unitPriceController.text.trim());
      if (unitPrice == null || unitPrice <= 0) {
        _showValidationError(l10n.errValidUnitPriceFor(liveGarment.name));
        return;
      }
    }

    final totalAmount = double.parse(_totalAmountController.text.trim());
    final advanceAmount = double.tryParse(_advanceController.text.trim()) ?? 0;
    final discountAmount =
        double.tryParse(_discountController.text.trim()) ?? 0;
    final firstItemTemplateId = liveGarmentFor(
      _selectedItems.first.garment,
    ).measurementTemplates.first.id;

    final items = _selectedItems.map((item) {
      final liveGarment = liveGarmentFor(item.garment);
      final unitPrice = double.parse(item.unitPriceController.text.trim());
      final measurements = fieldNamesFor(liveGarment)
          .map(
            (field) => OrderMeasurementInput(
              fieldName: field,
              fieldValue: _controllerFor(item.garment.id, field).text.trim(),
              unit: 'inch',
            ),
          )
          .where((m) => m.fieldValue.isNotEmpty)
          .toList();

      return OrderItemInput(
        garmentTypeId: liveGarment.id,
        quantity: item.quantity,
        unitPrice: unitPrice,
        description: item.descriptionController.text.trim().isEmpty
            ? null
            : item.descriptionController.text.trim(),
        measurements: measurements,
      );
    }).toList();

    final request = CreateOrderRequest(
      customerId: _selectedCustomer!.id,
      templateId: firstItemTemplateId,
      priority: _selectedPriority,
      deliveryDate: _deliveryDate!,
      promisedDate: _deliveryDate,
      totalAmount: totalAmount,
      advanceAmount: advanceAmount,
      discountAmount: discountAmount,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      referenceImagePath: _referenceImagePath,
      items: items,
    );
    if (widget.isEditMode) {
      context.read<UpdateOrderBloc>().add(
        UpdateOrderSubmitted(
          orderId: widget.existingOrder!.id,
          request: request,
        ),
      );
    } else {
      context.read<CreateOrderBloc>().add(CreateOrderSubmitted(request));
    }
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final maxWidth = sizes.sizeClass == AppSizeClass.small
        ? double.infinity
        : 640.0;

    return BlocListener<GarmentListBloc, GarmentListState>(
      listenWhen: (previous, current) =>
          !_prefillApplied &&
          current.status == GarmentListStatus.success &&
          _pendingPrefillItems != null,
      listener: (context, state) {
        _prefillApplied = true;
        for (final itemDetail in _pendingPrefillItems!) {
          final garment = state.garments.firstWhere(
            (g) => g.id == itemDetail.garmentTypeId,
            orElse: () => GarmentModel(
              id: itemDetail.garmentTypeId,
              shopId: 0,
              name: itemDetail.garmentTypeName ?? 'Item',
              description: '',
              category: '',
              isActive: true,
              createdAt: '',
              updatedAt: '',
              measurementTemplates: const [],
            ),
          );

          final selectedItem = _SelectedOrderItem(
            garment: garment,
            quantity: itemDetail.quantity,
          );
          _attachUnitPriceListener(selectedItem);
          selectedItem.unitPriceController.text = itemDetail.unitPrice;
          selectedItem.descriptionController.text =
              itemDetail.description ?? '';

          for (final m in itemDetail.measurements) {
            _controllerFor(garment.id, m.fieldName).text = m.fieldValue;
          }

          setState(() => _selectedItems.add(selectedItem));
        }
      },
      child: BlocConsumer<CreateOrderBloc, CreateOrderState>(
        listener: (context, state) {
          if (state.status == CreateOrderStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.orderCreatedSuccess(state.order?.orderNumber ?? ''),
                ),
                backgroundColor: Colors.green.shade600,
                behavior: SnackBarBehavior.floating,
              ),
            );
            Navigator.of(context).maybePop(state.order);
          }
          if (state.status == CreateOrderStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? l10n.failedToCreateOrder),
                backgroundColor: Colors.red.shade600,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, createState) {
          return BlocConsumer<UpdateOrderBloc, UpdateOrderState>(
            listener: (context, updateState) {
              if (updateState.status == UpdateOrderStatus.success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      l10n.orderUpdatedSuccess(
                        updateState.order?.orderNumber ?? '',
                      ),
                    ),
                    backgroundColor: Colors.green.shade600,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                Navigator.of(context).maybePop(updateState.order);
              }
              if (updateState.status == UpdateOrderStatus.failure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      updateState.errorMessage ?? l10n.failedToUpdateOrder,
                    ),
                    backgroundColor: Colors.red.shade600,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            builder: (context, updateState) {
              final isSubmitting = widget.isEditMode
                  ? updateState.status == UpdateOrderStatus.loading
                  : createState.status == CreateOrderStatus.loading;

              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle.light,
                child: Scaffold(
                  backgroundColor: AppColors.background,
                  body: Stack(
                    children: [
                      Column(
                        children: [
                          AppHeader(sizes: sizes, title: l10n.newOrderTitle),
                          Expanded(
                            child: SafeArea(
                              top: false,
                              bottom: false,
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: maxWidth,
                                  ),
                                  child: SingleChildScrollView(
                                    padding: EdgeInsets.fromLTRB(
                                      sizes.horizontalPadding,
                                      sizes.cardSpacing * 1.3,
                                      sizes.horizontalPadding,
                                      sizes.cardSpacing,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SectionLabel(
                                          text: l10n.sectionCustomer,
                                          sizes: sizes,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 0.7,
                                        ),
                                        _selectedCustomer == null
                                            ? OutlinedAddButton(
                                                label:
                                                    l10n.selectCustomerButton,
                                                icon: Icons
                                                    .person_add_alt_1_rounded,
                                                sizes: sizes,
                                                onTap: _openCustomerPicker,
                                              )
                                            : SelectedCustomerCard(
                                                customer: _selectedCustomer!,
                                                sizes: sizes,
                                                onChange: _openCustomerPicker,
                                              ),
                                        SizedBox(height: sizes.cardSpacing * 2),

                                        SectionLabel(
                                          text: l10n.sectionCategorySizes,
                                          sizes: sizes,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 0.7,
                                        ),
                                        BlocBuilder<
                                          GarmentListBloc,
                                          GarmentListState
                                        >(
                                          builder: (context, garmentState) {
                                            if (garmentState.status ==
                                                    GarmentListStatus.loading &&
                                                garmentState.garments.isEmpty) {
                                              return const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 20,
                                                ),
                                                child: Center(
                                                  child: SpinKitWave(
                                                    color: AppColors.primary,
                                                    size: 28,
                                                  ),
                                                ),
                                              );
                                            }
                                            if (garmentState.status ==
                                                    GarmentListStatus.failure &&
                                                garmentState.garments.isEmpty) {
                                              return Padding(
                                                padding: EdgeInsets.symmetric(
                                                  vertical: sizes.cardSpacing,
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      garmentState
                                                              .errorMessage ??
                                                          l10n.failedToLoadCategories,
                                                      style: AppFonts.style(
                                                        color: AppColors.black
                                                            .withValues(
                                                              alpha: 0.5,
                                                            ),
                                                        fontSize:
                                                            sizes
                                                                .labelFontSize -
                                                            1,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      height:
                                                          sizes.cardSpacing *
                                                          0.5,
                                                    ),
                                                    TextButton(
                                                      onPressed: () => context
                                                          .read<
                                                            GarmentListBloc
                                                          >()
                                                          .add(
                                                            const GarmentListRequested(),
                                                          ),
                                                      child: Text(
                                                        l10n.retry,
                                                        style:
                                                            AppFonts.style(
                                                              color: AppColors
                                                                  .primaryDark,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }
                                            return _CategoryChips(
                                              garments: garmentState.garments,
                                              selectedItems: _selectedItems,
                                              sizes: sizes,
                                              onSelect: _toggleCategory,
                                              onAddCategory:
                                                  _showAddCategorySheet,
                                            );
                                          },
                                        ),
                                        if (_selectedItems.isNotEmpty) ...[
                                          SizedBox(
                                            height: sizes.cardSpacing * 1.2,
                                          ),
                                          BlocBuilder<
                                            GarmentListBloc,
                                            GarmentListState
                                          >(
                                            builder: (context, listState) {
                                              GarmentModel liveGarment(
                                                GarmentModel fallback,
                                              ) {
                                                return listState.garments
                                                    .firstWhere(
                                                      (g) =>
                                                          g.id == fallback.id,
                                                      orElse: () => fallback,
                                                    );
                                              }

                                              return Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  for (
                                                    int i = 0;
                                                    i < _selectedItems.length;
                                                    i++
                                                  ) ...[
                                                    _SelectedItemCard(
                                                      item: _selectedItems[i],
                                                      liveGarment: liveGarment(
                                                        _selectedItems[i]
                                                            .garment,
                                                      ),
                                                      sizes: sizes,
                                                      controllerFor: (field) =>
                                                          _controllerFor(
                                                            _selectedItems[i]
                                                                .garment
                                                                .id,
                                                            field,
                                                          ),
                                                      onAddField: () =>
                                                          _showAddFieldSheet(
                                                            liveGarment(
                                                              _selectedItems[i]
                                                                  .garment,
                                                            ),
                                                          ),
                                                      onQuantityChanged:
                                                          (
                                                            delta,
                                                          ) => _changeQuantity(
                                                            _selectedItems[i],
                                                            delta,
                                                          ),
                                                      onRemove: () =>
                                                          _removeSelectedItem(
                                                            _selectedItems[i],
                                                          ),
                                                    ),
                                                    if (i !=
                                                        _selectedItems.length -
                                                            1)
                                                      SizedBox(
                                                        height:
                                                            sizes.cardSpacing,
                                                      ),
                                                  ],
                                                ],
                                              );
                                            },
                                          ),
                                        ],
                                        SizedBox(height: sizes.cardSpacing * 2),

                                        SectionLabel(
                                          text: l10n.sectionReferencePhoto,
                                          sizes: sizes,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 0.7,
                                        ),
                                        _ReferencePhotoPicker(
                                          sizes: sizes,
                                          imagePath: _referenceImagePath,
                                          onTap: _pickReferenceImage,
                                        ),
                                        SizedBox(height: sizes.cardSpacing * 2),

                                        /* _SectionLabel(
                                          text: 'Style Details',
                                          sizes: sizes,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 0.7,
                                        ),
                                        for (final entry
                                            in _styleOptions.entries) ...[
                                          _StyleOptionRow(
                                            label: entry.key,
                                            options: entry.value,
                                            selected:
                                                _selectedStyles[entry.key],
                                            sizes: sizes,
                                            onSelected: (value) => setState(
                                              () => _selectedStyles[entry.key] =
                                                  value,
                                            ),
                                          ),
                                          SizedBox(height: sizes.cardSpacing),
                                        ],*/
                                        SectionLabel(
                                          text: l10n.sectionPriority,
                                          sizes: sizes,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 0.7,
                                        ),
                                        Wrap(
                                          spacing: sizes.cardSpacing * 0.5,
                                          children: [
                                            for (final p in const [
                                              'LOW',
                                              'NORMAL',
                                              'HIGH',
                                              'URGENT',
                                            ])
                                              ChoiceChip(
                                                label: Text(switch (p) {
                                                  'LOW' => l10n.priorityLow,
                                                  'HIGH' => l10n.priorityHigh,
                                                  'URGENT' => l10n.priorityUrgent,
                                                  _ => l10n.priorityNormal,
                                                }),
                                                selected:
                                                    _selectedPriority == p,
                                                checkmarkColor: AppColors.white,
                                                selectedColor:
                                                    AppColors.primary,
                                                labelStyle: AppFonts.style(
                                                  color: _selectedPriority == p
                                                      ? AppColors.white
                                                      : AppColors.black
                                                            .withValues(
                                                              alpha: 0.6,
                                                            ),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                backgroundColor:
                                                    AppColors.surface,
                                                onSelected: (_) => setState(
                                                  () => _selectedPriority = p,
                                                ),
                                              ),
                                          ],
                                        ),
                                        SizedBox(height: sizes.cardSpacing * 2),

                                        SectionLabel(
                                          text: l10n.sectionDeliveryPayment,
                                          sizes: sizes,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 0.7,
                                        ),
                                        DeliveryDatePicker(
                                          date: _deliveryDate,
                                          sizes: sizes,
                                          onTap: _pickDeliveryDate,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 1.1,
                                        ),
                                        AppTextField(
                                          controller: _totalAmountController,
                                          label: l10n.totalAmountLabel,
                                          hint: l10n.totalAmountHint,
                                          icon: Icons.currency_rupee_rounded,
                                          keyboardType: TextInputType.number,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 1.1,
                                        ),
                                        AppTextField(
                                          controller: _advanceController,
                                          label: l10n.advanceAmountLabel,
                                          hint: l10n.advanceAmountHint,
                                          icon: Icons.currency_rupee_rounded,
                                          keyboardType: TextInputType.number,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 1.1,
                                        ),
                                        AppTextField(
                                          controller: _discountController,
                                          label:
                                              l10n.discountAmountOptionalLabel,
                                          hint: l10n.discountAmountHint,
                                          icon: Icons.percent_rounded,
                                          keyboardType: TextInputType.number,
                                        ),
                                        SizedBox(height: sizes.cardSpacing * 2),

                                        SectionLabel(
                                          text: l10n.sectionNotes,
                                          sizes: sizes,
                                        ),
                                        SizedBox(
                                          height: sizes.cardSpacing * 0.7,
                                        ),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: AppTextField(
                                                controller: _notesController,
                                                label: l10n
                                                    .specialInstructionsLabel,
                                                hint: l10n
                                                    .specialInstructionsHint,
                                                icon: Icons.notes_rounded,
                                                maxLines: 3,
                                              ),
                                            ),
                                            SizedBox(
                                              width: sizes.cardSpacing * 0.6,
                                            ),
                                            MicButton(
                                              isListening: _isListening,
                                              onTap: _toggleListening,
                                              sizes: sizes,
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: sizes.cardSpacing * 3),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          BottomBar(
                            sizes: sizes,
                            maxWidth: maxWidth,
                            isLoading: isSubmitting,
                            label: widget.isEditMode
                                ? l10n.updateOrderButton
                                : l10n.createOrderButton,
                            onCreate: isSubmitting ? () {} : _createOrder,
                          ),
                        ],
                      ),
                      if (isSubmitting)
                        Container(
                          color: Colors.black.withValues(alpha: 0.35),
                          child: const Center(
                            child: SpinKitWave(
                              color: AppColors.primary,
                              size: 36,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class MicButton extends StatelessWidget {
  final bool isListening;
  final VoidCallback onTap;
  final AppSizes sizes;

  const MicButton({
    required this.isListening,
    required this.onTap,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(50),
      child: InkWell(
        borderRadius: BorderRadius.circular(50),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isListening
                ? Colors.red.shade600
                : AppColors.primary.withValues(alpha: 0.15),
          ),
          child: Icon(
            isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
            color: isListening ? Colors.white : AppColors.primaryDark,
            size: sizes.iconSize * 0.5,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small section label used above each block of the form.
// ---------------------------------------------------------------------------
class SectionLabel extends StatelessWidget {
  final String text;
  final AppSizes sizes;

  const SectionLabel({required this.text, required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppFonts.style(
        color: AppColors.black,
        fontSize: sizes.labelFontSize + 2,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dashed-style outlined button — used for "Select Customer" / "Add New
// Customer" actions.
// ---------------------------------------------------------------------------
class OutlinedAddButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final AppSizes sizes;
  final VoidCallback onTap;

  const OutlinedAddButton({
    required this.label,
    this.icon = Icons.add_rounded,
    required this.sizes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.6),
              width: 1.4,
            ),
            color: AppColors.primary.withValues(alpha: 0.06),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: AppColors.primaryDark,
                size: sizes.iconSize * 0.5,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppFonts.style(
                  color: AppColors.primaryDark,
                  fontSize: sizes.labelFontSize + 1,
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
// Selected customer summary card, with a "Change" action.
// ---------------------------------------------------------------------------
class SelectedCustomerCard extends StatelessWidget {
  final CustomerModel customer;
  final AppSizes sizes;
  final VoidCallback onChange;

  const SelectedCustomerCard({
    required this.customer,
    required this.sizes,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.5),
                width: 1.6,
              ),
            ),
            child: CircleAvatar(
              radius: sizes.iconSize * 0.5,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              backgroundImage:
                  (customer.image != null && customer.image!.isNotEmpty)
                  ? NetworkImage(customer.image!)
                  : null,
              child: (customer.image == null || customer.image!.isEmpty)
                  ? Text(
                      customer.name.isNotEmpty
                          ? customer.name[0].toUpperCase()
                          : '?',
                      style: AppFonts.style(
                        color: AppColors.primaryDark,
                        fontSize: sizes.labelFontSize + 2,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
          ),
          SizedBox(width: sizes.cardSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.style(
                    color: AppColors.black,
                    fontSize: sizes.labelFontSize + 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  customer.mobileNumber,
                  style: AppFonts.style(
                    color: AppColors.black.withValues(alpha: 0.55),
                    fontSize: sizes.labelFontSize - 1,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onChange,
            child: Text(
              l10n.changeLabel,
              style: AppFonts.style(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
                fontSize: sizes.labelFontSize - 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Customer row inside the "pick a customer" bottom sheet.
// ---------------------------------------------------------------------------
class _CustomerPickTile extends StatelessWidget {
  final CustomerModel customer;
  final AppSizes sizes;
  final VoidCallback onTap;

  const _CustomerPickTile({
    required this.customer,
    required this.sizes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              CircleAvatar(
                radius: sizes.iconSize * 0.45,
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                backgroundImage:
                    (customer.image != null && customer.image!.isNotEmpty)
                    ? NetworkImage(customer.image!)
                    : null,
                child: (customer.image == null || customer.image!.isEmpty)
                    ? Text(
                        customer.name.isNotEmpty
                            ? customer.name[0].toUpperCase()
                            : '?',
                        style: AppFonts.style(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : null,
              ),
              SizedBox(width: sizes.cardSpacing * 0.8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: AppFonts.style(
                        color: AppColors.black,
                        fontWeight: FontWeight.w700,
                        fontSize: sizes.labelFontSize,
                      ),
                    ),
                    Text(
                      customer.mobileNumber,
                      style: AppFonts.style(
                        color: AppColors.black.withValues(alpha: 0.5),
                        fontSize: sizes.labelFontSize - 2,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.black.withValues(alpha: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Search field used inside bottom sheets.
// ---------------------------------------------------------------------------
class _SheetSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool autofocus;
  final ValueChanged<String> onChanged;

  const _SheetSearchField({
    required this.controller,
    required this.hint,
    this.autofocus = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.08)),
      ),
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        onChanged: onChanged,
        style: AppFonts.style(
          color: AppColors.black,
          fontSize: sizes.labelFontSize + 1,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppFonts.style(
            color: AppColors.black.withValues(alpha: 0.35),
            fontSize: sizes.labelFontSize + 1,
          ),
          prefixIcon: Icon(Icons.search_rounded, color: AppColors.primaryDark),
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
// Category chip row + "+ Add" chip. A category is "active" (highlighted)
// as soon as it's part of the order — tapping again removes it. Now
// backed by live GarmentModel data instead of local mock categories.
// ---------------------------------------------------------------------------
class _CategoryChips extends StatelessWidget {
  final List<GarmentModel> garments;
  final List<_SelectedOrderItem> selectedItems;
  final AppSizes sizes;
  final ValueChanged<GarmentModel> onSelect;
  final VoidCallback onAddCategory;

  const _CategoryChips({
    required this.garments,
    required this.selectedItems,
    required this.sizes,
    required this.onSelect,
    required this.onAddCategory,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: sizes.cardSpacing * 0.5,
      runSpacing: sizes.cardSpacing * 0.5,
      children: [
        for (final garment in garments)
          _CategoryChip(
            label: garment.name,
            icon: Icons.checkroom_rounded,
            active: selectedItems.any((item) => item.garment.id == garment.id),
            color: GarmentColors.colorFor(garment.name),
            sizes: sizes,
            onTap: () => onSelect(garment),
          ),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onAddCategory,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_rounded,
                  size: sizes.labelFontSize + 2,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: 4),
                Text(
                  l10n.addChipLabel,
                  style: AppFonts.style(
                    color: AppColors.primaryDark,
                    fontSize: sizes.labelFontSize - 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final Color color;
  final AppSizes sizes;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.color,
    required this.sizes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? color : color.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? Icons.check_rounded : icon,
              size: sizes.labelFontSize + 3,
              color: active ? AppColors.white : GarmentColors.darken(color),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppFonts.style(
                color: active ? AppColors.white : GarmentColors.darken(color),
                fontSize: sizes.labelFontSize - 1,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Card for one selected order item — category header with quantity
// stepper + remove action, followed by that garment's measurement fields.
// ---------------------------------------------------------------------------
class _SelectedItemCard extends StatelessWidget {
  final _SelectedOrderItem item;
  final GarmentModel liveGarment;
  final AppSizes sizes;
  final TextEditingController Function(String field) controllerFor;
  final VoidCallback onAddField;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  const _SelectedItemCard({
    required this.item,
    required this.liveGarment,
    required this.sizes,
    required this.controllerFor,
    required this.onAddField,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  List<TemplateFieldModel> get _fields {
    final seen = <String>{};
    final fields = <TemplateFieldModel>[];
    for (final template in liveGarment.measurementTemplates) {
      for (final field in template.fields) {
        if (seen.add(field.name)) fields.add(field);
      }
    }
    return fields;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = GarmentColors.colorFor(liveGarment.name);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.checkroom_rounded,
                color: GarmentColors.darken(color),
                size: sizes.iconSize * 0.5,
              ),
              SizedBox(width: sizes.cardSpacing * 0.6),
              Expanded(
                child: Text(
                  liveGarment.name,
                  style: AppFonts.style(
                    color: AppColors.black,
                    fontSize: sizes.labelFontSize + 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _QuantityStepper(
                quantity: item.quantity,
                sizes: sizes,
                onChanged: onQuantityChanged,
              ),
              SizedBox(width: sizes.cardSpacing * 0.4),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onRemove,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    Icons.close_rounded,
                    color: AppColors.black.withValues(alpha: 0.4),
                    size: sizes.iconSize * 0.45,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: sizes.cardSpacing * 0.9),
          Row(
            children: [
              Expanded(
                child: _SmallLabelledField(
                  controller: item.unitPriceController,
                  label: l10n.unitPriceLabel,
                  hint: l10n.unitPriceHint,
                  keyboardType: TextInputType.number,
                  sizes: sizes,
                ),
              ),
              SizedBox(width: sizes.cardSpacing * 0.6),
              Expanded(
                child: _SmallLabelledField(
                  controller: item.descriptionController,
                  label: l10n.descriptionOptionalLabel,
                  hint: l10n.descriptionHint,
                  sizes: sizes,
                ),
              ),
            ],
          ),
          SizedBox(height: sizes.cardSpacing * 0.9),

          _MeasurementFields(
            garmentName: liveGarment.name,
            fields: _fields,
            sizes: sizes,
            controllerFor: controllerFor,
            onAddField: onAddField,
            isLoadingHistory: item.isFetchingHistory,
            accentColor: color,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small labelled text field used for unit price / description on each item.
// ---------------------------------------------------------------------------
class _SmallLabelledField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final AppSizes sizes;

  const _SmallLabelledField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.style(
            color: AppColors.black.withValues(alpha: 0.55),
            fontSize: sizes.labelFontSize - 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.black.withValues(alpha: 0.08)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: AppFonts.style(
              color: AppColors.black,
              fontSize: sizes.labelFontSize,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppFonts.style(
                color: AppColors.black.withValues(alpha: 0.35),
                fontSize: sizes.labelFontSize,
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 10,
              ),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Quantity −/+ stepper used on each selected item card.
// ---------------------------------------------------------------------------
class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final AppSizes sizes;
  final ValueChanged<int> onChanged;

  const _QuantityStepper({
    required this.quantity,
    required this.sizes,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.black.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(10),
            ),
            onTap: () => onChanged(-1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Icon(
                Icons.remove_rounded,
                size: sizes.labelFontSize + 4,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          SizedBox(
            width: sizes.labelFontSize + 10,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: AppFonts.style(
                color: AppColors.black,
                fontSize: sizes.labelFontSize + 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          InkWell(
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(10),
            ),
            onTap: () => onChanged(1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Icon(
                Icons.add_rounded,
                size: sizes.labelFontSize + 4,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Measurement input fields for a given garment — driven by field names
// flattened from that garment's measurementTemplates, plus a button that
// opens the real "Add Measurement Field" sheet (POST /templates).
// ---------------------------------------------------------------------------
// ---------------------------------------------------------------------------
// Measurement input fields — redesigned for quick, comfortable use on the
// shop floor: bigger tap targets, a +/- 0.5 stepper (the most common
// tailoring increment), a body-part icon per field, and the unit shown as
// a clear pill instead of tiny label text.
// ---------------------------------------------------------------------------
class _MeasurementFields extends StatelessWidget {
  final String garmentName;
  final List<TemplateFieldModel> fields;
  final AppSizes sizes;
  final TextEditingController Function(String) controllerFor;
  final VoidCallback onAddField;
  final bool isLoadingHistory;
  final Color accentColor;

  const _MeasurementFields({
    required this.garmentName,
    required this.fields,
    required this.sizes,
    required this.controllerFor,
    required this.onAddField,
    this.isLoadingHistory = false,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final columns = sizes.sizeClass == AppSizeClass.small ? 1 : 2;
    final focusNodes = List.generate(fields.length, (_) => FocusNode());

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$garmentName sizes',
            style: AppFonts.style(
              color: GarmentColors.darken(accentColor),
              fontSize: sizes.labelFontSize - 1,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (isLoadingHistory) ...[
            SizedBox(height: sizes.cardSpacing * 0.5),
            Row(
              children: [
                SizedBox(
                  width: 13,
                  height: 13,
                  child: SpinKitWave(color: accentColor, size: 13),
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.checkingPreviousMeasurements,
                  style: AppFonts.style(
                    color: AppColors.black.withValues(alpha: 0.45),
                    fontSize: sizes.captionFontSize,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: sizes.cardSpacing * 0.8),
          if (fields.isEmpty)
            Text(
              l10n.noSizesYet,
              style: AppFonts.style(
                color: AppColors.black.withValues(alpha: 0.4),
                fontSize: sizes.labelFontSize - 1,
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: fields.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: sizes.cardSpacing * 0.6,
                mainAxisSpacing: sizes.cardSpacing * 0.6,
                mainAxisExtent: sizes.sizeClass == AppSizeClass.small
                    ? 96
                    : sizes.sizeClass == AppSizeClass.medium
                    ? 98
                    : 100,
              ),
              itemBuilder: (context, index) {
                final field = fields[fields.length - 1 - index];

                return _MeasurementInput(
                  label: field.name,
                  unit: field.unit,
                  controller: controllerFor(field.name),
                  sizes: sizes,
                  accentColor: accentColor,
                  focusNode: focusNodes[fields.length - 1 - index],
                  onSubmitted: () {
                    if (index + 1 < focusNodes.length) {
                      FocusScope.of(context).requestFocus(
                        focusNodes[fields.length - 1 - (index + 1)],
                      );
                    } else {
                      FocusScope.of(context).unfocus();
                    }
                  },
                );
              },
            ),
          SizedBox(height: sizes.cardSpacing),
          OutlinedAddButton(
            label: l10n.addMeasurementFieldTitle,
            sizes: sizes,
            onTap: onAddField,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One measurement card — big centered number, −/+ 0.5 steppers on either
// side (fastest way to nudge a value without opening the keyboard), a
// body-part icon + label up top, and the unit as a small pill.
// ---------------------------------------------------------------------------
// ---------------------------------------------------------------------------
// One measurement card — icon + label + unit pill up top, then a big,
// direct-entry number field below. No steppers — tailor just taps and
// types the number, then hits "Next" on the keyboard to jump straight to
// the next field without touching the screen again.
// ---------------------------------------------------------------------------
class _MeasurementInput extends StatelessWidget {
  final String label;
  final String unit;
  final TextEditingController controller;
  final AppSizes sizes;
  final Color accentColor;
  final FocusNode? focusNode;
  final VoidCallback? onSubmitted;

  const _MeasurementInput({
    required this.label,
    required this.unit,
    required this.controller,
    required this.sizes,
    required this.accentColor,
    this.focusNode,
    this.onSubmitted,
  });

  static IconData _iconFor(String label) {
    final l = label.toLowerCase();
    if (l.contains('chest') || l.contains('cup') || l.contains('seena')) {
      return Icons.straighten_rounded;
    }
    if (l.contains('waist') || l.contains('kamar')) {
      return Icons.horizontal_rule_rounded;
    }
    if (l.contains('hip')) return Icons.panorama_fish_eye_rounded;
    if (l.contains('shoulder')) return Icons.accessibility_new_rounded;
    if (l.contains('sleeve') || l.contains('aastin') || l.contains('bazu')) {
      return Icons.back_hand_rounded;
    }
    if (l.contains('collar') || l.contains('coller') || l.contains('gala')) {
      return Icons.circle_outlined;
    }
    if (l.contains('length') || l.contains('lenght') || l.contains('lambai')) {
      return Icons.height_rounded;
    }
    if (l.contains('thigh') || l.contains('jaang')) {
      return Icons.airline_seat_legroom_normal_rounded;
    }
    if (l.contains('bottom') || l.contains('ghutna') || l.contains('knee')) {
      return Icons.expand_more_rounded;
    }
    if (l.contains('bicep')) return Icons.fitness_center_rounded;
    return Icons.straighten_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final rawUnit = unit.trim();
    final unitLabel = rawUnit.isEmpty
        ? 'inc'
        : (rawUnit.toLowerCase() == 'inch' ? 'inc' : rawUnit);
    final darkAccent = GarmentColors.darken(accentColor);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: sizes.sizeClass == AppSizeClass.small ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _iconFor(label),
                size: sizes.labelFontSize + 2,
                color: darkAccent,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.style(
                    color: AppColors.black.withValues(alpha: 0.7),
                    fontSize: sizes.labelFontSize - 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  unitLabel,
                  style: AppFonts.style(
                    color: darkAccent,
                    fontSize: sizes.captionFontSize,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: sizes.sizeClass == AppSizeClass.small ? 3 : 5),
          TextField(
            controller: controller,
            focusNode: focusNode,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => onSubmitted?.call(),
            style: AppFonts.style(
              color: AppColors.black,
              fontSize: sizes.labelFontSize + 6,
              fontWeight: FontWeight.w800,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: '—',
              hintStyle: AppFonts.style(
                color: AppColors.black.withValues(alpha: 0.25),
                fontSize: sizes.labelFontSize + 6,
              ),
              filled: true,
              fillColor: accentColor.withValues(alpha: 0.06),
              contentPadding: EdgeInsets.symmetric(
                vertical: sizes.sizeClass == AppSizeClass.small ? 7 : 9,
                horizontal: 4,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: accentColor, width: 1.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reference photo picker — same visual language as AddCustomerScreen's.
// ---------------------------------------------------------------------------
class _ReferencePhotoPicker extends StatelessWidget {
  final AppSizes sizes;
  final String? imagePath;
  final VoidCallback onTap;

  const _ReferencePhotoPicker({
    required this.sizes,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: sizes.iconSize * 3.4,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.4),
            width: 1.4,
          ),
          image: imagePath != null
              ? DecorationImage(
                  image: FileImage(File(imagePath!)),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: imagePath == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_rounded,
                    color: AppColors.primaryDark,
                    size: sizes.iconSize * 0.8,
                  ),
                  SizedBox(height: sizes.cardSpacing * 0.4),
                  Text(
                    l10n.addReferencePhotoHint,
                    style: AppFonts.style(
                      color: AppColors.black.withValues(alpha: 0.5),
                      fontSize: sizes.labelFontSize - 1,
                    ),
                  ),
                ],
              )
            : Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.black54,
                    child: Icon(
                      Icons.edit_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// A labelled row of selectable option chips (Collar Type, Sleeve, Fit...).
// ---------------------------------------------------------------------------
class _StyleOptionRow extends StatelessWidget {
  final String label;
  final List<String> options;
  final String? selected;
  final AppSizes sizes;
  final ValueChanged<String> onSelected;

  const _StyleOptionRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.sizes,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.style(
            color: AppColors.black.withValues(alpha: 0.7),
            fontSize: sizes.labelFontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: sizes.cardSpacing * 0.5),
        Wrap(
          spacing: sizes.cardSpacing * 0.5,
          runSpacing: sizes.cardSpacing * 0.5,
          children: [
            for (final option in options)
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onSelected(option),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: selected == option
                        ? AppColors.primary
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected == option
                          ? AppColors.primary
                          : AppColors.black.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    option,
                    style: AppFonts.style(
                      color: selected == option
                          ? AppColors.white
                          : AppColors.black.withValues(alpha: 0.6),
                      fontSize: sizes.labelFontSize - 1,
                      fontWeight: selected == option
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Delivery date field — tap to open the date picker.
// ---------------------------------------------------------------------------
class DeliveryDatePicker extends StatelessWidget {
  final DateTime? date;
  final AppSizes sizes;
  final VoidCallback onTap;

  const DeliveryDatePicker({
    required this.date,
    required this.sizes,
    required this.onTap,
  });

  String _format(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.black.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.event_rounded,
              color: AppColors.primaryDark,
              size: sizes.iconSize * 0.5,
            ),
            SizedBox(width: sizes.cardSpacing * 0.7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.deliveryDateLabel,
                    style: AppFonts.style(
                      color: AppColors.black.withValues(alpha: 0.5),
                      fontSize: sizes.labelFontSize - 2,
                    ),
                  ),
                  Text(
                    date != null ? _format(date!) : l10n.selectDeliveryDateHint,
                    style: AppFonts.style(
                      color: AppColors.black,
                      fontSize: sizes.labelFontSize + 1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.black.withValues(alpha: 0.3),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small solid gold button — reused for bottom-sheet confirms. Supports an
// optional loading state (spinner replaces label) for API-backed sheets.
// ---------------------------------------------------------------------------
class _PrimaryButton extends StatelessWidget {
  final String label;
  final AppSizes sizes;
  final bool isLoading;
  final VoidCallback onTap;

  const _PrimaryButton({
    required this.label,
    required this.sizes,
    this.isLoading = false,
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
                    child: SpinKitWave(color: AppColors.black, size: 18),
                  )
                : Text(
                    label,
                    style: AppFonts.style(
                      color: AppColors.black,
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

// ---------------------------------------------------------------------------
// Fixed bottom bar with the final "Create Order" action — stays visible
// without the tailor needing to scroll all the way down.
// ---------------------------------------------------------------------------
class BottomBar extends StatelessWidget {
  final AppSizes sizes;
  final double maxWidth;
  final bool isLoading;
  final String label;
  final VoidCallback onCreate;

  const BottomBar({
    required this.sizes,
    required this.maxWidth,
    this.isLoading = false,
    required this.onCreate,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                sizes.horizontalPadding,
                sizes.cardSpacing * 0.7,
                sizes.horizontalPadding,
                sizes.cardSpacing * 0.7,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: isLoading ? null : onCreate,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        label,
                        style: AppFonts.style(
                          color: AppColors.white,
                          fontSize: sizes.labelFontSize + 2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom-sheet body for picking a customer — backed by live API data via
// CustomerListBloc. Supports client-side search filtering on the loaded
// page(s) and infinite scroll to fetch more.
// ---------------------------------------------------------------------------
class CustomerPickerSheet extends StatefulWidget {
  final AppSizes sizes;
  final TextEditingController searchController;

  const CustomerPickerSheet({
    required this.sizes,
    required this.searchController,
  });

  @override
  State<CustomerPickerSheet> createState() => CustomerPickerSheetState();
}

class CustomerPickerSheetState extends State<CustomerPickerSheet> {
  final ScrollController _scrollController = ScrollController();
  String _query = '';
  bool _showAddForm = false;

  // Quick-add fields — kept minimal on purpose.
  final _addNameController = TextEditingController();
  final _addNumberController = TextEditingController();
  final _addAddressController = TextEditingController();
  File? _addImage;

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
    _addNameController.dispose();
    _addNumberController.dispose();
    _addAddressController.dispose();

    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 150;
    if (_scrollController.position.pixels >= threshold) {
      context.read<CustomerListBloc>().add(
        const CustomerListLoadMoreRequested(),
      );
    }
  }

  List<CustomerModel> _filter(List<CustomerModel> customers) {
    if (_query.trim().isEmpty) return customers;
    final q = _query.toLowerCase();
    return customers
        .where(
          (c) => c.name.toLowerCase().contains(q) || c.mobileNumber.contains(q),
        )
        .toList();
  }

  Future<void> _pickAddImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.photo_camera_outlined,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(l10n.takePhotoOption, style: AppFonts.style()),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(
                    l10n.chooseFromGalleryOption,
                    style: AppFonts.style(),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return;
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1080,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() => _addImage = File(picked.path));
    }
  }

  String? _validateAddName(String? v) =>
      (v == null || v.trim().isEmpty) ? l10n.errEnterName : null;

  String? _validateAddNumber(String? v) {
    if (v == null || v.trim().isEmpty) return l10n.errEnterNumber;
    final digitsOnly = v.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length != 10) return l10n.errValidMobile10Digit;
    return null;
  }

  final _addFormKey = GlobalKey<FormState>();

  void _submitAdd() {
    FocusScope.of(context).unfocus();
    if (!_addFormKey.currentState!.validate()) return;

    context.read<AddCustomerBloc>().add(
      AddCustomerSubmitted(
        name: _addNameController.text.trim(),
        mobileNumber: _addNumberController.text.trim(),
        email: '',
        address: _addAddressController.text.trim(),
        city: '',
        state: '',
        pincode: '',
        notes: '',
        image: _addImage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = widget.sizes;

    return BlocListener<AddCustomerBloc, AddCustomerState>(
      listener: (context, state) {
        if (state.status == AddCustomerStatus.success &&
            state.customer != null) {
          Navigator.of(context).pop(state.customer);
        }
        if (state.status == AddCustomerStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l10n.failedToAddCustomer),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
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
          child: _showAddForm ? _buildAddForm(sizes) : _buildPickerList(sizes),
        ),
      ),
    );
  }

  Widget _buildPickerList(AppSizes sizes) {
    return Column(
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
          l10n.selectCustomerSheetTitle,
          style: AppFonts.style(
            color: AppColors.black,
            fontSize: sizes.titleFontSize - 2,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: sizes.cardSpacing),
        _SheetSearchField(
          controller: widget.searchController,
          hint: l10n.searchByNameOrNumberHint,
          onChanged: (query) => setState(() => _query = query),
        ),
        SizedBox(height: sizes.cardSpacing),
        Flexible(
          child: BlocBuilder<CustomerListBloc, CustomerListState>(
            builder: (context, state) {
              final isFirstLoad =
                  state.status == CustomerListStatus.loading &&
                  state.customers.isEmpty;

              if (isFirstLoad) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: SpinKitWave(color: AppColors.primary, size: 32),
                  ),
                );
              }

              if (state.status == CustomerListStatus.failure &&
                  state.customers.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Column(
                    children: [
                      Icon(
                        Icons.wifi_off_rounded,
                        color: AppColors.black.withValues(alpha: 0.25),
                        size: sizes.iconSize * 1.4,
                      ),
                      SizedBox(height: sizes.cardSpacing * 0.6),
                      Text(
                        state.errorMessage ?? l10n.failedToLoadCustomers,
                        textAlign: TextAlign.center,
                        style: AppFonts.style(
                          color: AppColors.black.withValues(alpha: 0.5),
                          fontSize: sizes.labelFontSize,
                        ),
                      ),
                      SizedBox(height: sizes.cardSpacing * 0.6),
                      TextButton(
                        onPressed: () => context.read<CustomerListBloc>().add(
                          const CustomerListRequested(),
                        ),
                        child: Text(
                          l10n.retry,
                          style: AppFonts.style(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final filtered = _filter(state.customers);

              if (filtered.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: sizes.cardSpacing * 2,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.person_search_rounded,
                        color: AppColors.black.withValues(alpha: 0.25),
                        size: sizes.iconSize * 1.4,
                      ),
                      SizedBox(height: sizes.cardSpacing * 0.6),
                      Text(
                        l10n.noMatchingCustomer,
                        style: AppFonts.style(
                          color: AppColors.black.withValues(alpha: 0.5),
                          fontSize: sizes.labelFontSize,
                        ),
                      ),
                    ],
                  ),
                );
              }

              final showLoadMore =
                  _query.trim().isEmpty &&
                  state.status == CustomerListStatus.loadingMore;

              return ListView.separated(
                controller: _scrollController,
                shrinkWrap: true,
                itemCount: filtered.length + (showLoadMore ? 1 : 0),
                separatorBuilder: (_, _) =>
                    SizedBox(height: sizes.cardSpacing * 0.5),
                itemBuilder: (context, index) {
                  if (index >= filtered.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: SpinKitWave(color: AppColors.primary, size: 22),
                      ),
                    );
                  }
                  final customer = filtered[index];
                  return _CustomerPickTile(
                    customer: customer,
                    sizes: sizes,
                    onTap: () => Navigator.of(context).pop(customer),
                  );
                },
              );
            },
          ),
        ),
        SizedBox(height: sizes.cardSpacing),
        OutlinedAddButton(
          label: l10n.addNewCustomerButton,
          sizes: sizes,
          onTap: () => setState(() => _showAddForm = true),
        ),
      ],
    );
  }

  Widget _buildAddForm(AppSizes sizes) {
    return BlocBuilder<AddCustomerBloc, AddCustomerState>(
      builder: (context, state) {
        final isLoading = state.status == AddCustomerStatus.loading;

        return SingleChildScrollView(
          child: Form(
            key: _addFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: isLoading
                          ? null
                          : () => setState(() => _showAddForm = false),
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: AppColors.black,
                    ),
                    Text(
                      l10n.addNewCustomerButton,
                      style: AppFonts.style(
                        color: AppColors.black,
                        fontSize: sizes.titleFontSize - 2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: sizes.cardSpacing),

                // Photo
                Center(
                  child: GestureDetector(
                    onTap: isLoading ? null : _pickAddImage,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: sizes.iconSize * 2.2,
                          height: sizes.iconSize * 2.2,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                            image: _addImage != null
                                ? DecorationImage(
                                    image: FileImage(_addImage!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _addImage == null
                              ? Icon(
                                  Icons.person_rounded,
                                  color: AppColors.primary.withValues(
                                    alpha: 0.6,
                                  ),
                                  size: sizes.iconSize,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.background,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.camera_alt_rounded,
                              color: AppColors.white,
                              size: sizes.iconSize * 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: sizes.cardSpacing * 1.5),

                AppTextField(
                  controller: _addNameController,
                  label: l10n.nameLabel,
                  hint: l10n.enterCustomerNameHint,
                  icon: Icons.person_rounded,
                  validator: _validateAddName,
                ),
                SizedBox(height: sizes.cardSpacing * 1.1),

                AppTextField(
                  controller: _addNumberController,
                  label: l10n.mobileNumberLabel,
                  hint: l10n.enterPhoneNumberHint,
                  icon: Icons.call_rounded,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  validator: _validateAddNumber,
                ),
                SizedBox(height: sizes.cardSpacing * 1.1),

                AppTextField(
                  controller: _addAddressController,
                  label: l10n.addressOptionalLabel,
                  hint: l10n.enterAddressHint,
                  icon: Icons.location_on_rounded,
                  maxLines: 2,
                ),
                SizedBox(height: sizes.cardSpacing * 1.6),

                _PrimaryButton(
                  label: l10n.saveCustomerButton,
                  sizes: sizes,
                  isLoading: isLoading,
                  onTap: isLoading ? () {} : _submitAdd,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
