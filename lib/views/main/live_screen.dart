import 'package:appwrite/models.dart' as models;
import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/constants/events_details.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/services/appwrite/user_profile_service.dart';
import 'package:chat_app/utils/common_utils.dart';
import 'package:chat_app/views/main/private_chat_screen.dart';
import 'package:chat_app/views/main/socialfeeds_screen.dart';
import 'package:chat_app/views/widgets/custom_chat_appbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chat_app/views/main/event_screen.dart';
import '../widgets/chat_widget.dart';
import '../widgets/concert_card.dart';
import '../widgets/profile_grid.dart';
import '../widgets/profile_ranking.dart';
import 'package:chat_app/constants/profile_data.dart';
import 'package:chat_app/constants/profile_grid_data.dart';

class BottomNavController extends GetxController {
  var selectedIndex = 0.obs;

  void changeIndex(int index) {
    selectedIndex.value = index;
  }
}

class LiveScreen extends StatelessWidget {
  final BottomNavController navController = Get.put(BottomNavController());

  final List<String> titles = ["Live", "Chats", "Explore", "Events"];

  final List<Widget> screens = [
    const LiveScreenContent(),
    PrivateChatScreen(),
    const SocialFeedScreen(),
    const EventScreen(),
  ];

  LiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Obx(() =>
            CustomChatAppBar(title: titles[navController.selectedIndex.value])),
      ),
      body: Obx(() => screens[navController.selectedIndex.value]),
      bottomNavigationBar: Obx(
        () => Container(
          padding: EdgeInsets.symmetric(vertical: screenHeight * 0.005),
          color: Colors.grey[900],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.mic, "Live", 0, screenWidth, screenHeight),
              _buildNavItem(Icons.chat, "Chats", 1, screenWidth, screenHeight),
              _buildNavItem(
                  Icons.explore, "Explore", 2, screenWidth, screenHeight),
              _buildNavItem(
                  Icons.event, "Events", 3, screenWidth, screenHeight),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index,
      double screenWidth, double screenHeight) {
    bool isSelected = navController.selectedIndex.value == index;

    return GestureDetector(
      onTap: () => navController.changeIndex(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04, vertical: screenHeight * 0.005),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.typingColor : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: Colors.white, size: screenWidth * 0.05),
          ),
          SizedBox(height: screenHeight * 0.002),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: screenWidth * 0.03,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class LiveScreenContent extends StatefulWidget {
  const LiveScreenContent({super.key});

  @override
  State<LiveScreenContent> createState() => _LiveScreenContentState();
}

class _LiveScreenContentState extends State<LiveScreenContent> {
  models.Document? events;

  Future<void> fetchEvents() async {
    try {
      final result = await AppwriteService().databases.listDocuments(
          databaseId: AppWriteConstant.DATABASEID,
          collectionId: AppWriteConstant.Events_COLLECTION_ID);
      setState(() {
        events = result.documents.first;
      });
    } catch (e) {
      print('Error fetching events: $e');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchEvents();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileRanking(),
              if (events != null)
                GestureDetector(
                  onTap: () {
                    // Get.to(() => const EventDetailScreen());
                  },
                  child: ConcertCard(
                      imageUrl: UserProfileService.getImageUrl(
                          events!.data['image'].toString()),
                      eventName: events!.data['title'].toString(),
                      date: getMonthName(events!.data['date'].toString()),
                      month: getDay(events!.data['time'].toString())),
                ),
              // SizedBox(height: screenHeight * 0.02),
              // ProfileGrid(
              //   profiles: profileList,
              //   extraCount: extraProfilesCount,
              // ),
              SizedBox(height: screenHeight * 0.01),
              SizedBox(
                height: screenHeight * 0.5,
                child: ChatWidget(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
