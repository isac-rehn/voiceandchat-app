import 'package:chat_app/constants/app_colors.dart';
import 'package:flutter/material.dart';

class PlanButton extends StatelessWidget {
  final bool isSelected;

  final VoidCallback onPressed;

  const PlanButton({
    super.key,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.white,
        foregroundColor: isSelected ? Colors.blueAccent : Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onPressed: onPressed,
      child: Text("Subscribe now"),
    );
  }
}
