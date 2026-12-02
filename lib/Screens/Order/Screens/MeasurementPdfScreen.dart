import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';
import 'package:printing/printing.dart';

import '../../../AppColors.dart';
import '../../../Constants/AppSizeClass.dart';

// ---------------------------------------------------------------------------
// Measurement PDF Screen — shows the fetched PDF and lets the tailor
// share/print/save it directly from the preview toolbar.
// ---------------------------------------------------------------------------
class MeasurementPdfScreen extends StatelessWidget {
  final Uint8List pdfBytes;
  final String orderNumber;

  const MeasurementPdfScreen({
    super.key,
    required this.pdfBytes,
    required this.orderNumber,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = AppSizes.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.black),
        title: Text(
          'Measurement Sheet · $orderNumber',
          style: AppFonts.style(
            color: AppColors.black,
            fontWeight: FontWeight.w700,
            fontSize: sizes.labelFontSize + 2,
          ),
        ),
      ),
      body: PdfPreview(
        build: (format) async => pdfBytes,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        allowSharing: true,
        allowPrinting: true,
        pdfFileName: 'measurement_$orderNumber.pdf',
      ),
    );
  }
}