import 'dart:io';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/scanner_models.dart';
import '../../services/document_parsers.dart';
import '../../services/ocr_service.dart';

enum ScanMode { card, passbook }

class HomeScreenController extends GetxController {
  final ImagePicker _picker = ImagePicker();
  final OcrService _ocrService = OcrService();

  final Rx<ScanMode> mode = ScanMode.card.obs;
  final Rxn<File> imageFile = Rxn<File>();
  final Rxn<DocumentScanResult> result = Rxn<DocumentScanResult>();
  final RxBool isScanning = false.obs;

  String? _lastScanKey;

  void changeMode(ScanMode value) {
    mode.value = value;
    result.value = null;
  }

  Future<void> scanFromCamera() => _scan(ImageSource.camera);

  Future<void> uploadFromGallery() => _scan(ImageSource.gallery);

  Future<void> _scan(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
    );
    if (image == null) {
      return;
    }

    isScanning.value = true;
    imageFile.value = File(image.path);
    result.value = null;

    try {
      final rawText = await _ocrService.readText(image.path);
      final scanTextKey = rawText.replaceAll(RegExp(r'\s+'), ' ').trim();
      final normalizedKey = '${mode.value.name}:$scanTextKey';
      final isDuplicate = scanTextKey.isNotEmpty && normalizedKey == _lastScanKey;
      _lastScanKey = normalizedKey;

      result.value = mode.value == ScanMode.card
          ? _parseCardResult(rawText, isDuplicate)
          : _parsePassbookResult(rawText, isDuplicate);
    } catch (_) {
      result.value = const DocumentScanResult(
        rawText: '',
        errorMessage: 'Could not read this image. Try a clearer, flatter scan.',
      );
    } finally {
      isScanning.value = false;
    }
  }

  DocumentScanResult _parseCardResult(String rawText, bool isDuplicate) {
    final details = parseCard(rawText);
    return DocumentScanResult(
      rawText: rawText,
      cardDetails: details,
      isDuplicate: isDuplicate,
      errorMessage: details.hasData
          ? null
          : 'No valid card details found. Keep the card centered and avoid glare.',
    );
  }

  DocumentScanResult _parsePassbookResult(String rawText, bool isDuplicate) {
    final details = parsePassbook(rawText);
    return DocumentScanResult(
      rawText: rawText,
      bankDetails: details,
      isDuplicate: isDuplicate,
      errorMessage: details.hasData
          ? null
          : 'No bank details found. Try scanning the page with account details.',
    );
  }
}
