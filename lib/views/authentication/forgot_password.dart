import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/controller/auth/auth_controller.dart';
import 'package:chat_app/views/authentication/email_sucess.dart';
import 'package:chat_app/views/widgets/custom_button.dart';
import 'package:chat_app/views/widgets/custom_input_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  AuthController controller = Get.put(AuthController());

  @override
  void initState() {
    super.initState();

    controller.emailController.clear();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.black,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.08, vertical: screenHeight * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: screenHeight * 0.05),
              Text(
                "Forgot Password?",
                style: TextStyle(
                  fontSize: screenWidth * 0.07,
                  fontWeight: FontWeight.normal,
                  color: AppColors.white,
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                "Enter your email below to continue",
                style: TextStyle(
                  color: AppColors.grey,
                  fontSize: screenWidth * 0.04,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Form(
                key: controller.formKeyForgotPassword,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomInputField(
                      hintText: "Enter your email address",
                      controller: controller.emailController,
                      icon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: controller.validateEmail,
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                    text: "Reset Password",
                    onPressed: () {
                      Get.to(() => EmailSucess(key: UniqueKey()));
                    }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
