import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/controller/notification_controller.dart';
import 'package:chat_app/views/widgets/build_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeleteNotification extends StatelessWidget {
  final NotificationController controller;

  const DeleteNotification({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width * 0.75;
    final double height = MediaQuery.of(context).size.height * 0.2;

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
                "Are you sure you want to delete all notifications?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: height * 0.1),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  BuildButton(
                    text: "No",
                    bgColor: Colors.grey[800]!,
                    textColor: AppColors.white,
                    onTap: () => Get.back(),
                  ),
                  BuildButton(
                    text: "Yes",
                    bgColor: AppColors.typingColor,
                    textColor: Colors.white,
                    onTap: () {
                      controller.notifications.clear();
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
}
