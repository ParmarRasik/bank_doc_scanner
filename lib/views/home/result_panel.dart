import 'package:flutter/material.dart';

import '../../controllers/home/home_screen_controller.dart';
import '../../models/scanner_models.dart';
import '../../resources/color_code.dart';
import '../../resources/custom_style.dart';

class ResultPanel extends StatelessWidget {
  const ResultPanel({
    super.key,
    required this.mode,
    required this.result,
  });

  final ScanMode mode;
  final DocumentScanResult result;

  @override
  Widget build(BuildContext context) {
    final error = result.errorMessage;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ColorCode.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ColorCode.scannerBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  error == null
                      ? Icons.check_circle_outline
                      : Icons.error_outline,
                  color: error == null
                      ? ColorCode.successColor
                      : ColorCode.warningColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    error == null ? 'Extracted data' : 'Scan needs attention',
                    style: CustomStyle.scannerTitle,
                  ),
                ),
              ],
            ),
            if (result.isDuplicate) ...[
              const SizedBox(height: 10),
              Text(
                'Duplicate scan detected. Showing the latest result.',
                style: CustomStyle.scannerBody,
              ),
            ],
            if (error != null) ...[
              const SizedBox(height: 10),
              Text(error, style: CustomStyle.scannerBody),
            ],
            const SizedBox(height: 14),
            if (mode == ScanMode.card)
              _CardFields(details: result.cardDetails)
            else
              _BankFields(details: result.bankDetails),
            if (result.rawText.trim().isNotEmpty) ...[
              const SizedBox(height: 16),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('OCR text', style: CustomStyle.scannerTitle),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SelectableText(
                      result.rawText.trim(),
                      style: CustomStyle.scannerBody,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CardFields extends StatelessWidget {
  const _CardFields({required this.details});

  final CardDetails? details;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _FieldRow('Card number', details?.maskedCardNumber),
        _FieldRow('Expiry date', details?.expiryDate),
        _FieldRow('Card holder', details?.cardHolderName),
      ],
    );
  }
}

class _BankFields extends StatelessWidget {
  const _BankFields({required this.details});

  final BankDetails? details;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _FieldRow('Account holder', details?.accountHolderName),
        _FieldRow('Account number', details?.accountNumber),
        _FieldRow('IFSC code', details?.ifscCode),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow(this.label, this.value);

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: CustomStyle.scannerFieldLabel,
            ),
          ),
          Expanded(
            child: SelectableText(
              value?.isNotEmpty == true ? value! : 'Not found',
              style: CustomStyle.scannerFieldValue,
            ),
          ),
        ],
      ),
    );
  }
}
