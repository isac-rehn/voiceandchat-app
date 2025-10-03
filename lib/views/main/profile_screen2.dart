import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/views/main/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chat_app/controller/profile_controller.dart';

class ProfileScreen2 extends StatelessWidget {
  final ProfileController controller = Get.put(ProfileController());

  ProfileScreen2({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double avatarRadius = screenWidth * 0.18;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                ClipPath(
                  clipper: FlatBottomClipper(),
                  child: Container(
                    height: screenHeight * 0.23,
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/jpg/concert.jpeg"),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -avatarRadius * 1.1,
                  child: CircleAvatar(
                    radius: avatarRadius + 6,
                    backgroundColor: Colors.black,
                    child: CircleAvatar(
                      radius: avatarRadius,
                      backgroundImage: AssetImage("assets/jpg/profile.jpg"),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: avatarRadius * 1.2),
            Text(
              "Alex Marshall",
              style: TextStyle(
                color: AppColors.primaryBlue,
                fontSize: screenWidth * 0.06,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: screenHeight * 0.005),
            const Text("Interior Designer",
                style: TextStyle(color: Colors.grey)),
            SizedBox(height: screenHeight * 0.005),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_on, color: Colors.grey, size: 16),
                SizedBox(width: 4),
                Text("Lagos, USA", style: TextStyle(color: Colors.grey)),
              ],
            ),
            SizedBox(height: screenHeight * 0.01),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {
                Get.to(ProfilePage());
              },
              child: const Text("Edit Profile",
                  style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.07),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _tabButton("Media", 0, screenHeight, screenWidth),
                      SizedBox(width: screenWidth * 0.01),
                      _tabButton("Likes", 1, screenHeight, screenWidth),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Divider(color: Colors.grey, thickness: 1),
                      ),
                      SizedBox(width: screenWidth * 0.01),
                      Expanded(
                        child: Divider(color: Colors.grey, thickness: 1),
                      ),
                    ],
                  ),
                  SizedBox(height: screenWidth * 0.02),
                ],
              ),
            ),
            Expanded(
              child: Obx(() => controller.selectedTab.value == 0
                  ? _mediaGrid(screenWidth)
                  : _likesGrid(screenWidth)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(
      String title, int index, double screenWidth, double screenHeight) {
    return GestureDetector(
      onTap: () => controller.selectedTab.value = index,
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.01, vertical: screenHeight * 0.005),
        child: Obx(() => Text(
              title,
              style: TextStyle(
                color: controller.selectedTab.value == index
                    ? AppColors.primaryBlue
                    : Colors.grey,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            )),
      ),
    );
  }

  Widget _mediaGrid(double screenWidth) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.07),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.6,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          "assets/jpg/profile.jpg",
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _likesGrid(double screenWidth) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.07),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.6,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset("assets/jpg/concert.jpeg", fit: BoxFit.cover),
      ),
    );
  }
}

class FlatBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height); // Left bottom
    path.lineTo(size.width, size.height); // Flat bottom
    path.lineTo(size.width, 0); // Right top
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
