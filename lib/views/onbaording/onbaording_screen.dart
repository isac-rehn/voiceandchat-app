import 'package:appwrite/appwrite.dart';
import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/controller/auth/auth_controller.dart';
import 'package:chat_app/models/location_sate.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chat_app/views/widgets/custom_button.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  AuthController controller = Get.put(AuthController());

  bool isPermissionAllowed = false;

  RxBool isLoading = true.obs;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // controller.isloginUser();
      requestLocationPermission();
    });
  }

  Future<void> requestLocationPermission() async {
    AppWriteConstant.currentLocationState = null;
    var status = await ph.Permission.location.request();
    if (status.isDenied) {
      isPermissionAllowed = false;
      Get.snackbar(
        "Error",
        "Allow permission to proceed!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } else {
      isPermissionAllowed = true;
      var state = await getCurrentState();

      if (state != null) {
        state = transliterateArabicIfNeeded(state);
        var location = await getStateForCurrentLocation(state);
        if (location != null) {
          isLoading.value = false;
          AppWriteConstant.currentLocationState = location;
          controller.isloginUser();
        } else {
          await setNewState(state);
          requestLocationPermission();
          // Get.snackbar(
          //   "Error",
          //   "Failed to identifiy state!",
          //   snackPosition: SnackPosition.BOTTOM,
          //   backgroundColor: Colors.redAccent,
          //   colorText: Colors.white,
          // );
        }
      } else {
        Get.snackbar(
          "Error",
          "Failed to identifiy state!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    }
  }

  String transliterateArabicIfNeeded(String input) {
    final arabicToLatin = {
      'ا': 'a',
      'ب': 'b',
      'ت': 't',
      'ث': 'th',
      'ج': 'j',
      'ح': 'h',
      'خ': 'kh',
      'د': 'd',
      'ذ': 'dh',
      'ر': 'r',
      'ز': 'z',
      'س': 's',
      'ش': 'sh',
      'ص': 's',
      'ض': 'd',
      'ط': 't',
      'ظ': 'z',
      'ع': 'a',
      'غ': 'gh',
      'ف': 'f',
      'ق': 'q',
      'ك': 'k',
      'ل': 'l',
      'م': 'm',
      'ن': 'n',
      'ه': 'h',
      'و': 'w',
      'ي': 'y',
      'ء': 'a',
      'ئ': 'a',
      'ؤ': 'w',
      'ى': 'a',
      'ة': 'h',
      'أ': 'a',
      'إ': 'i',
      'آ': 'a',
    };

    // Check if string contains Arabic characters (Unicode range)
    final containsArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(input);

    if (!containsArabic) return input;

    // Transliterate Arabic to Latin
    return input.split('').map((char) => arabicToLatin[char] ?? '').join();
  }

  Future<String?> getCurrentState() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String? stateFullName = placemarks.first.administrativeArea;

      return stateFullName;
    } catch (e) {
      print("Error getting state code: $e");
      return null;
    }
  }

  Future<LocationState?> getStateForCurrentLocation(String name) async {
    final result = await AppwriteService().databases.listDocuments(
      databaseId: AppWriteConstant.DATABASEID,
      collectionId: AppWriteConstant.STATE_COLLECTION_ID,
      queries: [
        Query.equal('name', name),
      ],
    );

    if (result.documents.isNotEmpty) {
      var state = result.documents.first;

      LocationState locationState = LocationState.fromJson(state.data);

      print(state.data);
      return locationState;
    }

    return null;
  }

  Future<bool> setNewState(String name) async {
    try {
      var id = name.trim().replaceAll(' ', '');
      await AppwriteService().databases.createDocument(
        databaseId: AppWriteConstant.DATABASEID,
        collectionId: AppWriteConstant.STATE_COLLECTION_ID,
        documentId: id,
        data: {
          'id': id,
          'name': name,
          'code': id,
          'groupid': id,
        },
      );
      return true;
    } catch (e) {
      print(e);
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.08,
            vertical: screenHeight * 0.05,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/pngs/onbaording.png",
                  width: screenWidth * 0.6,
                  height: screenHeight * 0.3,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: screenHeight * 0.03),
                Text(
                  "Connect, Chat, and Belong",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: screenWidth * 0.06,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
                SizedBox(height: screenHeight * 0.015),
                Text(
                  "Engage in real-time conversations with people from your city or state.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.w400,
                    color: AppColors.white,
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                Obx(
                  () {
                    return SizedBox(
                      width: double.infinity,
                      child: isLoading.value
                          ? Center(child: CircularProgressIndicator())
                          : CustomButton(
                              text: "Get Started",
                              onPressed: () {
                                if (AppWriteConstant.currentLocationState !=
                                    null) {
                                  Get.toNamed("/signUpScreen");
                                } else {
                                  Get.snackbar(
                                    "Error",
                                    "Failed to identifiy state!",
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.redAccent,
                                    colorText: Colors.white,
                                  );
                                }
                              }),
                    );
                  },
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
