import 'dart:io';

import 'package:flutter/material.dart';

import '../../resources/color_code.dart';

class ImagePreview extends StatelessWidget {
  const ImagePreview({
    super.key,
    required this.imageFile,
    required this.isScanning,
  });

  final File? imageFile;
  final bool isScanning;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ColorCode.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: ColorCode.scannerBorder),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageFile != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(imageFile!, fit: BoxFit.cover),
              )
            else
              const Center(
                child: Icon(
                  Icons.document_scanner_outlined,
                  size: 72,
                  color: ColorCode.scannerPlaceholder,
                ),
              ),
            if (isScanning)
              const ColoredBox(
                color: ColorCode.scannerOverlay,
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
