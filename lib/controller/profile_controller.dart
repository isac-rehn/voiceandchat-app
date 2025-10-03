import 'dart:io';
import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/services/appwrite/user_profile_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ProfileController extends GetxController {
  Rx<File?> selectedImage = Rx<File?>(null);
  var selectedTab = 0.obs;

  var nameController = TextEditingController();
  var usernameController = TextEditingController();
  var languageController = TextEditingController();
  var dobController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  final userProfileService = UserProfileService();

  RxBool isLoading = false.obs;

  UserProfile? userProfile;

  RxString profileImage = "".obs;

  Future<void> pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      var status = await Permission.camera.request();
      if (status.isDenied || status.isPermanentlyDenied) {
        Get.snackbar("Permission Denied", "Camera access is required!");
        return;
      }
    } else if (source == ImageSource.gallery) {
      if (Platform.isAndroid) {
        var sdkVersion = await getAndroidVersion();

        if (sdkVersion >= 33) {
          var mediaStatus = await Permission.photos.request();
          if (mediaStatus.isDenied || mediaStatus.isPermanentlyDenied) {
            Get.snackbar("Permission Denied", "Gallery access is required!");
            return;
          }
        } else {
          var storageStatus = await Permission.storage.request();
          if (storageStatus.isDenied || storageStatus.isPermanentlyDenied) {
            Get.snackbar("Permission Denied", "Gallery access is required!");
            return;
          }
        }
      }
    }

    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      selectedImage.value = File(image.path);
    }
  }

  Future<int> getAndroidVersion() async {
    var version = await Process.run('getprop', ['ro.build.version.sdk']);
    return int.tryParse(version.stdout.trim()) ?? 0;
  }

  Future<void> updateProfile() async {
    if (nameController.text.isEmpty) {
      Get.snackbar("Invalid", "Name is required");
      return;
    } else if (usernameController.text.isEmpty) {
      Get.snackbar("Invalid", "Username is required");
      return;
    } else {
      isLoading.value = true;
      await userProfileService.updateUserProfile(
        UserProfile(
          id: AppWriteConstant.user!.$id,
          name: nameController.text,
          email: AppWriteConstant.user!.email,
          dob: dobController.text,
          language: languageController.text,
          imageUrl: null, // will be replaced if file provided
        ),
        imageFile: selectedImage.value, // nullable
      );
      isLoading.value = false;
      Get.snackbar(
        "Success",
        "Profile Updated Successfully!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  void fetchUserProfile() async {
    isLoading.value = true;
    userProfile =
        await userProfileService.fetchUserProfile(AppWriteConstant.user!.$id);

    if (userProfile != null) {
      nameController.text = userProfile!.name;
      usernameController.text = userProfile!.name;
      dobController.text = userProfile!.dob ?? "";
      languageController.text = userProfile!.language ?? "";
    }
    profileImage.value =
        UserProfileService.getImageUrl(userProfile!.imageUrl ?? "");
    isLoading.value = false;
  }
}
