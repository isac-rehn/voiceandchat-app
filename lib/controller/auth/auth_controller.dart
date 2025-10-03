import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/services/appwrite/user_profile_service.dart';
import 'package:chat_app/views/authentication/Signin_screen.dart';
import 'package:chat_app/views/authentication/signup_sucess.dart';
import 'package:chat_app/views/main/live_screen.dart';
import 'package:chat_app/views/webpanel/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  RxBool isLoading = false.obs;

  var emailController = TextEditingController();
  var passwordController = TextEditingController();
  var nameController = TextEditingController();
  var confirmPasswordController = TextEditingController();

  var isPasswordVisible = false.obs;
  var isConfirmPasswordVisible = false.obs;
  var isTermsAccepted = false.obs;
  var isRememberMeChecked = false.obs;

  final formKeyForgotPassword = GlobalKey<FormState>();

  final appwriteService = AppwriteService();
  final userProfileService = UserProfileService();

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Full name is required";
    }
    // if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
    //   return "Enter a valid name";
    // }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Email is required";
    }
    if (!GetUtils.isEmail(value)) {
      return "Enter a valid email";
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Password is required";
    }
    if (value.length < 8) {
      return "Password must be at least 8 characters long";
    }
    // if (!RegExp(r'[A-Z]').hasMatch(value)) {
    //   return "Must contain at least one uppercase letter";
    // }
    // if (!RegExp(r'[a-z]').hasMatch(value)) {
    //   return "Must contain at least one lowercase letter";
    // }
    // if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
    //   return "Must contain at least one special character";
    // }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Confirm password is required";
    }
    if (value != passwordController.text) {
      return "Passwords do not match";
    }
    return null;
  }

  void validateSignUpForm() async {
    if (!isTermsAccepted.value) {
      Get.snackbar(
        "Terms & Conditions",
        "You must accept the terms and conditions",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    var user = await appwriteService.signUp(
        nameController.text, emailController.text, passwordController.text);
    if (user != null) {
      Get.snackbar(
        "Success",
        "Account Created Successfully!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Future.delayed(const Duration(seconds: 1), () {
        clearFields();

        Get.to(() => SignupSucess(key: UniqueKey()));
      });
    } else {
      Get.snackbar(
        "Signup Failed",
        "Incorrect Detail",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    isLoading.value = false;
  }

  void login(String email, String password) async {
    isLoading.value = true;
    var session = await appwriteService.login(email, password);
    if (session != null) {
      print('Login successful: ${session.userId}');
      Get.snackbar(
        "Success",
        "Signed In Successfully!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      isloginUser();
    } else {
      Get.snackbar(
        "Login Failed",
        "Incorrect Detail",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    isLoading.value = false;
  }

  void adminLogin(String email, String password) async {
    isLoading.value = true;
    var session = await appwriteService.login(email, password);
    if (session != null) {
      print('Login successful: ${session.userId}');
      await Future.delayed(Duration(seconds: 3));
      if (await checkIsAdmin()) {
        Get.snackbar(
          "Success",
          "Signed In Successfully!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        moveToAdminHomeScreen();
      } else {
        Get.snackbar(
          "Failed",
          "Invalid Account !",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        appwriteService.logout();
      }
    } else {
      Get.snackbar(
        "Login Failed",
        "Incorrect Detail",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
    isLoading.value = false;
  }

  void clearFields() {
    emailController.clear();
    passwordController.clear();
    nameController.clear();
    confirmPasswordController.clear();
    isTermsAccepted.value = false;
  }

  void isloginUser() async {
    if (await appwriteService.isLoggedIn()) {
      checkForAccountStatus();
    }
  }

  void isAdminLogined() async {
    if (await appwriteService.isLoggedIn()) {
      moveToAdminHomeScreen();
    }
  }

  void checkForAccountStatus() async {
    if (await isActiveUser()) {
      moveToLiveScreen();
    } else {
      Get.snackbar(
        "Failed",
        "Account Banned!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      appwriteService.logout();
      Get.offAll(() => SigninScreen());
    }
  }

  Future<bool> isActiveUser() async {
    var profile =
        await userProfileService.fetchUserProfile(AppWriteConstant.user!.$id);

    AppWriteConstant.userProfile = profile;

    if (profile.isactive != "true") {
      return false;
    } else {
      AppWriteConstant.isFreePlan = profile.planid == "0" ? true : false;
      return true;
    }
  }

  Future<bool> checkIsAdmin() async {
    try {
      var profile =
          await userProfileService.fetchUserProfile(AppWriteConstant.user!.$id);

      if ((profile.type ?? 'user') != "admin") {
        return false;
      } else
        return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  void moveToLiveScreen() {
    Future.delayed(const Duration(seconds: 1), () {
      clearFields();

      Get.offAll(() => LiveScreen(key: UniqueKey()));
    });
  }

  void moveToAdminHomeScreen() {
    Future.delayed(const Duration(seconds: 1), () {
      clearFields();

      Get.offAll(() => AdminHomePage(key: UniqueKey()));
    });
  }
}
