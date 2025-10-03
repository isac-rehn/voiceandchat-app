import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/views/widgets/build_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MuteNotification extends StatelessWidget {
  final RxString selectedMuteOption;
  final VoidCallback onMute;

  const MuteNotification({
    super.key,
    required this.selectedMuteOption,
    required this.onMute,
  });

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width * 0.75;
    final double height = MediaQuery.of(context).size.height * 0.4;

    return Dialog(
      backgroundColor: AppColors.messageColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: SizedBox(
        width: width,
        height: height,
        child: Padding(
          padding: EdgeInsets.all(width * 0.05),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Mute Notifications",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: height * 0.05),
              _buildRadioOption("24 hours"),
              _buildRadioOption("1 week"),
              _buildRadioOption("Always"),
              SizedBox(height: height * 0.05),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  BuildButton(
                    text: "Cancel",
                    bgColor: Colors.grey[800]!,
                    textColor: AppColors.white,
                    onTap: () => Get.back(),
                  ),
                  BuildButton(
                    text: "Mute",
                    bgColor: AppColors.typingColor,
                    textColor: AppColors.white,
                    onTap: () {
                      onMute();
                      Get.back();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioOption(String label) {
    return Obx(
      () => RadioListTile<String>(
        value: label,
        groupValue: selectedMuteOption.value,
        onChanged: (value) {
          selectedMuteOption.value = value!;
        },
        title: Text(label, style: const TextStyle(color: Colors.white)),
        activeColor: AppColors.typingColor,
      ),
    );
  }
}
