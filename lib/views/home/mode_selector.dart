import 'package:flutter/material.dart';

import '../../controllers/home/home_screen_controller.dart';
import '../../resources/custom_style.dart';

class ModeSelector extends StatelessWidget {
  const ModeSelector({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final ScanMode mode;
  final ValueChanged<ScanMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ScanMode>(
      segments: [
        ButtonSegment(
          value: ScanMode.card,
          icon: const Icon(Icons.credit_card),
          label: Text('Card', style: CustomStyle.scannerBody),
        ),
        ButtonSegment(
          value: ScanMode.passbook,
          icon: const Icon(Icons.account_balance_outlined),
          label: Text('Passbook', style: CustomStyle.scannerBody),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}
