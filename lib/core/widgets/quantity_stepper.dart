import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class QuantityStepper extends StatelessWidget {
  final int value;
  final Function(int) onChanged;
  final double size;

  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 40.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.inputTrack,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: Icons.remove,
            onTap: () => onChanged(value - 1),
            isPrimary: false,
            size: size,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '$value',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            onTap: () => onChanged(value + 1),
            isPrimary: true,
            size: size,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;
  final double size;

  const _StepperButton({
    required this.icon,
    required this.onTap,
    required this.isPrimary,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.navy : Colors.white,
          shape: BoxShape.circle,
          border: isPrimary ? null : Border.all(color: AppColors.border),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isPrimary ? Colors.white : AppColors.navy,
        ),
      ),
    );
  }
}
