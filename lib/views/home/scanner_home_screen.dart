import 'package:bank_doc_scanner/resources/color_code.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home/home_screen_controller.dart';
import '../../resources/custom_style.dart';
import 'image_preview.dart';
import 'mode_selector.dart';
import 'result_panel.dart';

class ScannerHomeScreen extends GetView<HomeScreenController> {
  const ScannerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bank Doc Scanner', style: CustomStyle.appbarTitle),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ModeSelector(
                mode: controller.mode.value,
                onChanged: controller.changeMode,
              ),
              const SizedBox(height: 16),
              ImagePreview(
                imageFile: controller.imageFile.value,
                isScanning: controller.isScanning.value,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: controller.isScanning.value
                          ? null
                          : () {
                              controller.scanFromCamera();
                            },
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(
                        'Camera',
                        style: CustomStyle.scannerButtonText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: controller.isScanning.value
                          ? null
                          : () {
                              controller.uploadFromGallery();
                            },
                      icon: const Icon(Icons.upload_file_outlined),
                      label: Text('Upload', style: CustomStyle.scannerButtonText.copyWith(color: ColorCode.primaryColor)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (controller.result.value != null)
                ResultPanel(
                  mode: controller.mode.value,
                  result: controller.result.value!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
