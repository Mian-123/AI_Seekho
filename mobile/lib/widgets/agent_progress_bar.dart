import 'package:flutter/material.dart';
import '../core/constants.dart';

/// Simple progress bar showing which of 5 pipeline steps is complete
class AgentProgressBar extends StatelessWidget {
  final int currentStep;
  const AgentProgressBar({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        return Container(
          width: 40,
          height: 8,
          decoration: BoxDecoration(
            color: index < currentStep ? AppConstants.primaryRed : AppConstants.ink3,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
