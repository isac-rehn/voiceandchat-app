import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/views/widgets/chat_widget.dart';
import 'package:chat_app/views/widgets/chat_appbar.dart';
import 'package:flutter/material.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
        backgroundColor: AppColors.black,
        appBar: ChatAppbar(),
        body: SafeArea(
            child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
          child: ChatWidget(),
        )));
  }
}
