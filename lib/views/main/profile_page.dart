import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/controller/profile_controller.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/views/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileController controller = Get.put(ProfileController());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        centerTitle: true,
        title: Text(
          'Profile',
          style: TextStyle(
              color: AppColors.white,
              fontSize: screenWidth * 0.06,
              fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: AppColors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight == double.infinity
                      ? 0
                      : constraints.maxHeight,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.08,
                      vertical: screenHeight * 0.02),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: screenHeight * 0.04),
                      Obx(
                        () => Center(
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              CircleAvatar(
                                radius: screenWidth * 0.2,
                                backgroundColor: Colors.grey[200],
                                child: ClipOval(
                                  child: controller.profileImage.isNotEmpty
                                      ? Image.network(
                                          controller.profileImage.value,
                                          width: screenWidth * 0.4,
                                          height: screenWidth * 0.4,
                                          fit: BoxFit.cover,
                                        )
                                      : controller.selectedImage.value != null
                                          ? Image.file(
                                              controller.selectedImage.value!,
                                              width: screenWidth * 0.4,
                                              height: screenWidth * 0.4,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.asset(
                                              "assets/pngs/user.png",
                                              width: screenWidth * 0.2,
                                              height: screenWidth * 0.2,
                                              fit: BoxFit.cover,
                                            ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _showImagePicker(context),
                                child: CircleAvatar(
                                    radius: screenWidth * 0.05,
                                    backgroundColor: AppColors.white,
                                    child: SvgPicture.asset(
                                      "assets/svgs/photo-camera-add.svg",
                                    )),
                              ),
                              if (!AppWriteConstant.isFreePlan)
                                Positioned(
                                  // left: 5,
                                  child: CircleAvatar(
                                      radius: screenWidth * 0.05,
                                      backgroundColor: AppColors.white,
                                      child: Image.asset(
                                        "assets/pngs/social-media.png",
                                      )),
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.07),
                      _buildTextField("Name", controller.nameController),
                      SizedBox(height: screenHeight * 0.03),
                      _buildTextField(
                          "Username", controller.usernameController),
                      SizedBox(height: screenHeight * 0.03),
                      _buildTextField(
                          "Language", controller.languageController),
                      SizedBox(height: screenHeight * 0.03),
                      _buildTextField(
                          "Date of Birth", controller.dobController),
                      SizedBox(height: screenHeight * 0.05),
                      Obx(() {
                        return SizedBox(
                          width: double.infinity,
                          child: controller.isLoading.value
                              ? Center(child: CircularProgressIndicator())
                              : CustomButton(
                                  text: "Save",
                                  onPressed: () {
                                    controller.updateProfile();
                                  }),
                        );
                      })
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      style: TextStyle(color: AppColors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.white),
        filled: true,
        fillColor: AppColors.messageColor,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.white),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.white, width: 2),
        ),
      ),
    );
  }

  void _showImagePicker(BuildContext context) {
    showModalBottomSheet(
      backgroundColor: AppColors.black,
      context: context,
      builder: (context) {
        return Container(
          height: 150,
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                "Choose Profile Picture",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      controller.pickImage(ImageSource.camera);
                      Get.back();
                    },
                    icon: Icon(
                      Icons.camera,
                      color: AppColors.white,
                    ),
                    label: Text(
                      "Camera",
                      style: TextStyle(color: AppColors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      controller.pickImage(ImageSource.gallery);
                      Get.back();
                    },
                    icon: Icon(Icons.image, color: AppColors.white),
                    label: Text(
                      "Gallery",
                      style: TextStyle(color: AppColors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
