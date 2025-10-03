import 'package:appwrite/appwrite.dart';
import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:flutter/material.dart';

class ProfileRanking extends StatefulWidget {
  ProfileRanking({
    super.key,
  });

  @override
  State<ProfileRanking> createState() => _ProfileRankingState();
}

class _ProfileRankingState extends State<ProfileRanking> {
  List<Map<String, String>>? profiles;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadRanks();
  }

  void loadRanks() async {
    var userId = AppWriteConstant.user!.$id;
    final result = await AppwriteService().databases.listDocuments(
      databaseId: AppWriteConstant.DATABASEID,
      collectionId: AppWriteConstant.POINTS_COLLECTION_ID,
      queries: [
        Query.equal('userid', userId),
      ],
    );

    if (result.total > 0) {
      final doc = result.documents.first;
      final currentPoints = doc.data['points'] ?? 0;
    }

    try {
      final result = await AppwriteService().databases.listDocuments(
        databaseId: AppWriteConstant.DATABASEID,
        collectionId: AppWriteConstant.POINTS_COLLECTION_ID,
        queries: [
          Query.orderDesc('points'),
          Query.limit(3),
        ],
      );

      var list = result.documents.map((doc) => doc.data).toList();
      profiles = [];
      int i = 0;
      list.forEach((e) {
        i++;
        profiles!.add(
          {
            "name": e['username'],
            "time": "",
            "image": "assets/jpg/profile.jpg",
            "rank": i.toString()
          },
        );
      });
      setState(() {});
    } catch (e) {
      print('Error fetching top users: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return profiles != null
        ? profiles!.isEmpty
            ? SizedBox()
            : SizedBox(
                height: screenWidth * 0.39,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    // 2nd Place
                    if (profiles!.length > 1)
                      Positioned(
                        left: 0,
                        bottom: screenWidth * 0.02,
                        child: _buildProfile(
                          profile: profiles![1],
                          isCenter: false,
                          screenWidth: screenWidth,
                        ),
                      ),

                    // 1st Place
                    Positioned(
                      bottom: screenWidth * 0.05,
                      left: screenWidth / 2 - (screenWidth * 0.14),
                      child: _buildProfile(
                        profile: profiles![0],
                        isCenter: true,
                        screenWidth: screenWidth,
                      ),
                    ),

                    // 3rd Place
                    if (profiles!.length > 2)
                      Positioned(
                        right: 0,
                        bottom: screenWidth * 0.02,
                        child: _buildProfile(
                          profile: profiles![2],
                          isCenter: false,
                          screenWidth: screenWidth,
                        ),
                      ),
                  ],
                ),
              )
        : SizedBox();
  }

  Widget _buildProfile({
    required Map<String, String>? profile,
    required bool isCenter,
    required double screenWidth,
  }) {
    double avatarSize = isCenter ? screenWidth * 0.17 : screenWidth * 0.14;

    return profile != null
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: avatarSize,
                    width: avatarSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: AppColors.primaryBlue, width: 2),
                      image: DecorationImage(
                        image: AssetImage(profile["image"]!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: -2,
                    right: -5,
                    child: CircleAvatar(
                      backgroundColor: AppColors.primaryBlue,
                      radius: screenWidth * 0.025,
                      child: Text(
                        profile["rank"]!,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.03,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenWidth * 0.015),
              Text(
                profile["name"]!,
                style: TextStyle(
                    color: Colors.white, fontSize: screenWidth * 0.035),
              ),
              Text(
                profile["time"]!,
                style: TextStyle(
                    color: Colors.grey, fontSize: screenWidth * 0.025),
              ),
            ],
          )
        : SizedBox();
  }
}
