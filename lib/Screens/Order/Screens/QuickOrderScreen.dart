import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';
import 'package:image_picker/image_picker.dart';
import '../Widget/order_form_parts.dart';
import 'package:tailorproo/Screens/Customer/Data/Models/CustomerModel.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../AppColors.dart';
import '../../../Constants/AppSizeClass.dart';
import '../../../Widget/AppHeader.dart';
import '../../../Widget/AppTextField.dart';
import '../../../Core/Network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../Customer/Bloc/AddCustomerBloc.dart';
import '../../Customer/Bloc/CustomerListBloc.dart';
import '../../Customer/Bloc/CustomerListEvent.dart';
import '../../Customer/Data/Repository/CustomerRepository.dart';
import '../Bloc/CreateOrderBloc.dart';
import '../Bloc/CreateOrderEvent.dart';
import '../Bloc/CreateOrderState.dart';
import '../Bloc/UpdateOrderBloc.dart';
import '../Bloc/UpdateOrderEvent.dart';
import '../Bloc/UpdateOrderState.dart';
import '../Data/Models/OrderModel.dart';
import '../Data/Repository/OrderRepository.dart';

// ---------------------------------------------------------------------------
// Quick Order — measurement slip ka photo + date + amount. Bas.
// Tailor ke paas time kam hota hai, isliye sirf zaroori cheezein.
// ---------------------------------------------------------------------------
class QuickOrderScreen extends StatelessWidget {
  final CustomerModel? customer;
  final OrderDetailModel? existingOrder; // edit mode

  const QuickOrderScreen({super.key, this.customer, this.existingOrder});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => CreateOrderBloc(OrderRepository(ApiClient())),
        ),
        BlocProvider(
          create: (_) => UpdateOrderBloc(OrderRepository(ApiClient())),
        ),
      ],
      child: _QuickOrderBody(customer: customer, existingOrder: existingOrder),
    );
  }
}

class _QuickOrderBody extends StatefulWidget {
  final CustomerModel? customer;
  final OrderDetailModel? existingOrder;

  const _QuickOrderBody({this.customer, this.existingOrder});

  bool get isEditMode => existingOrder != null;

  @override
  State<_QuickOrderBody> createState() => _QuickOrderBodyState();
}

class _QuickOrderBodyState extends State<_QuickOrderBody> {
  CustomerModel? _customer;
  String? _slipImagePath;
  String? _existingImageUrl;
  DateTime? _deliveryDate;
  final _totalController = TextEditingController();
  final _advanceController = TextEditingController();
  final _notesController = TextEditingController();

  AppLocalizations get l10n => AppLocalizations.of(context)!;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechEnabled = false;
  bool _isListening = false;
  String _notesTextBeforeListening = '';

  @override
  void initState() {
    super.initState();

    final order = widget.existingOrder;
    if (order != null) {
      _totalController.text = order.totalAmount;
      _advanceController.text = order.advanceAmount;
      _notesController.text = order.notes ?? '';
      _deliveryDate = DateTime.tryParse(order.deliveryDate)?.toLocal();
      _existingImageUrl = order.referenceImagePath;
      if (order.customer != null) {
        _customer = CustomerModel(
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
          image: order.customer!.image,
          createdAt: '',
          updatedAt: '',
        );
      }
    } else {
      _customer = widget.customer;
    }

    _totalController.addListener(_refresh);
    _advanceController.addListener(_refresh);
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
      // Pehle se likha hua text save karo, naya speech uske baad judega.
      _notesTextBeforeListening = _notesController.text;
      setState(() => _isListening = true);
      await _speech.listen(
        onResult: (result) {
          setState(() {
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

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _speech.stop();
    _totalController.dispose();
    _advanceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double get _total => double.tryParse(_totalController.text.trim()) ?? 0;

  double get _advance => double.tryParse(_advanceController.text.trim()) ?? 0;

  Future<CustomerModel?> showCustomerPicker(BuildContext context) {
    final sizes = AppSizes.of(context);
    final searchController = TextEditingController();

    return showModalBottomSheet<CustomerModel>(
      showDragHandle: false,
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

  Future<void> _selectCustomer() async {
    final picked = await showCustomerPicker(context);
    if (picked != null) setState(() => _customer = picked);
  }

  Future<void> _pickSlip() async {
    final source = await showModalBottomSheet<ImageSource>(
      showDragHandle: false,
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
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
      ),
    );
    if (source == null) return;

    try {
      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600, // slip ka text readable rahe
      );
      if (file != null && mounted) {
        setState(() => _slipImagePath = file.path);
      }
    } catch (e) {
      if (mounted) _showError(l10n.failedToPickImage(e.toString()));
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _deliveryDate ?? now.add(const Duration(days: 3));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(now) ? initial : now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: AppColors.black,
            onSurface: AppColors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _deliveryDate = picked);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _submit() {
    FocusScope.of(context).unfocus();

    if (_customer == null) return _showError(l10n.errSelectCustomer);
    if (_slipImagePath == null && _existingImageUrl == null) {
      return _showError(l10n.errAddMeasurementSlip);
    }
    if (_deliveryDate == null) return _showError(l10n.errSelectDeliveryDate);
    if (double.tryParse(_totalController.text.trim()) == null || _total <= 0) {
      return _showError(l10n.errValidTotalAmount);
    }
    if (_advance > _total) return _showError(l10n.errAdvanceMoreThanTotal);

    final notes = _notesController.text.trim();

    final request = QuickOrderRequest(
      customerId: _customer!.id,
      deliveryDate: _deliveryDate!,
      promisedDate: _deliveryDate,
      totalAmount: _total,
      advanceAmount: _advance,
      discountAmount: 0,
      notes: notes.isEmpty ? null : notes,
      imagePath: _slipImagePath,
    );

    if (widget.isEditMode) {
      context.read<UpdateOrderBloc>().add(
        UpdateQuickOrderSubmitted(
          orderId: widget.existingOrder!.id,
          request: request,
        ),
      );
    } else {
      context.read<CreateOrderBloc>().add(CreateQuickOrderSubmitted(request));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);
    final maxWidth = sizes.sizeClass == AppSizeClass.small
        ? double.infinity
        : 640.0;

    return BlocListener<UpdateOrderBloc, UpdateOrderState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, updateState) {
        if (updateState.status == UpdateOrderStatus.success) {
          Navigator.of(context).pop(updateState.order);
        }
        if (updateState.status == UpdateOrderStatus.failure) {
          _showError(updateState.errorMessage ?? l10n.failedToUpdateOrder);
        }
      },
      child: BlocConsumer<CreateOrderBloc, CreateOrderState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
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
            Navigator.of(context).pop(state.order);
          }
          if (state.status == CreateOrderStatus.failure) {
            _showError(state.errorMessage ?? l10n.failedToCreateOrder);
          }
        },
        builder: (context, state) {
          final updateState = context.watch<UpdateOrderBloc>().state;
          final isSubmitting = widget.isEditMode
              ? updateState.status == UpdateOrderStatus.loading
              : state.status == CreateOrderStatus.loading;
          final balance = _total - _advance;

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark,
            child: Scaffold(
              backgroundColor: AppColors.background,
              body: Stack(
                children: [
                  Column(
                    children: [
                      AppHeader(sizes: sizes, title: l10n.quickOrderTitle),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: maxWidth),
                            child: SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(
                                sizes.horizontalPadding,
                                sizes.cardSpacing * 1.3,
                                sizes.horizontalPadding,
                                sizes.cardSpacing,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // 1. Customer
                                  SectionLabel(
                                    text: l10n.sectionCustomer,
                                    sizes: sizes,
                                  ),
                                  SizedBox(height: sizes.cardSpacing * 0.7),
                                  _customer == null
                                      ? OutlinedAddButton(
                                          label: l10n.selectCustomerButton,
                                          icon: Icons.person_add_alt_1_rounded,
                                          sizes: sizes,
                                          onTap: _selectCustomer,
                                        )
                                      : SelectedCustomerCard(
                                          customer: _customer!,
                                          sizes: sizes,
                                          onChange: _selectCustomer,
                                        ),
                                  SizedBox(height: sizes.cardSpacing * 2),

                                  // 2. Measurement slip photo
                                  SectionLabel(
                                    text: l10n.sectionMeasurementSlip,
                                    sizes: sizes,
                                  ),
                                  SizedBox(height: sizes.cardSpacing * 0.7),
                                  _SlipPhotoPicker(
                                    sizes: sizes,
                                    imagePath: _slipImagePath,
                                    networkUrl: _existingImageUrl,
                                    hint: l10n.addMeasurementSlipHint,
                                    onTap: _pickSlip,
                                  ),
                                  SizedBox(height: sizes.cardSpacing * 2),

                                  // 3. Date + amount
                                  SectionLabel(
                                    text: l10n.sectionDeliveryPayment,
                                    sizes: sizes,
                                  ),
                                  SizedBox(height: sizes.cardSpacing * 0.7),
                                  DeliveryDatePicker(
                                    date: _deliveryDate,
                                    sizes: sizes,
                                    onTap: _pickDate,
                                  ),
                                  SizedBox(height: sizes.cardSpacing * 1.1),
                                  AppTextField(
                                    controller: _totalController,
                                    label: l10n.totalAmountLabel,
                                    hint: l10n.totalAmountHint,
                                    icon: Icons.currency_rupee_rounded,
                                    keyboardType: TextInputType.number,
                                  ),
                                  SizedBox(height: sizes.cardSpacing * 1.1),
                                  AppTextField(
                                    controller: _advanceController,
                                    label: l10n.advanceAmountLabel,
                                    hint: l10n.advanceAmountHint,
                                    icon: Icons.currency_rupee_rounded,
                                    keyboardType: TextInputType.number,
                                  ),
                                  if (_total > 0) ...[
                                    SizedBox(height: sizes.cardSpacing * 0.7),
                                    Text(
                                      '${l10n.balanceLabel}: ₹${balance < 0 ? 0 : balance.toStringAsFixed(balance == balance.roundToDouble() ? 0 : 2)}',
                                      style: AppFonts.style(
                                        color: AppColors.primaryDark,
                                        fontSize: sizes.labelFontSize,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: sizes.cardSpacing * 1.1),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: AppTextField(
                                          controller: _notesController,
                                          label: l10n.specialInstructionsLabel,
                                          hint: l10n.specialInstructionsHint,
                                          icon: Icons.notes_rounded,
                                          maxLines: 3,
                                        ),
                                      ),
                                      SizedBox(width: sizes.cardSpacing * 0.6),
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
                      BottomBar(
                        sizes: sizes,
                        maxWidth: maxWidth,
                        isLoading: isSubmitting,
                        label: widget.isEditMode
                            ? l10n.updateOrderButton
                            : l10n.createOrderButton,
                        onCreate: isSubmitting ? () {} : _submit,
                      ),
                    ],
                  ),
                  if (isSubmitting)
                    Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      child: const Center(
                        child: SizedBox(width: 36, height: 36, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SlipPhotoPicker extends StatelessWidget {
  final AppSizes sizes;
  final String? imagePath;
  final String? networkUrl;
  final String hint;
  final VoidCallback onTap;

  const _SlipPhotoPicker({
    required this.sizes,
    required this.imagePath,
    this.networkUrl,
    required this.hint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: sizes.iconSize * 5,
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
              : (networkUrl != null && networkUrl!.isNotEmpty)
              ? DecorationImage(
                  image: NetworkImage(networkUrl!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child:
            (imagePath == null && (networkUrl == null || networkUrl!.isEmpty))
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.document_scanner_rounded,
                    color: AppColors.primaryDark,
                    size: sizes.iconSize * 0.9,
                  ),
                  SizedBox(height: sizes.cardSpacing * 0.4),
                  Text(
                    hint,
                    textAlign: TextAlign.center,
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
                  child: const CircleAvatar(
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
