import 'package:chat_app/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showIconBackground;
  final Color iconBackgroundColor;
  final Color iconColor;

  const CustomAppBar({
    super.key,
    this.title,
    this.showIconBackground = true,
    this.iconBackgroundColor = Colors.black26,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return AppBar(
      backgroundColor: AppColors.black,
      centerTitle: title != null,
      title: title != null
          ? Text(
              title!,
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.05,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
      leading: Padding(
        padding: EdgeInsets.only(left: screenWidth * 0.05),
        child: Container(
          decoration: showIconBackground
              ? BoxDecoration(
                  color: iconBackgroundColor,
                  shape: BoxShape.circle,
                )
              : null,
          child: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: Icon(
              Icons.arrow_back_ios_new,
              color: iconColor,
              size: screenWidth * 0.045,
            ),
            splashRadius: screenWidth * 0.06,
          ),
        ),
      ),
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}
