import 'package:chat_app/constants/app_colors.dart';
import 'package:flutter/material.dart';

class ProfileGrid extends StatelessWidget {
  final List<Map<String, String>> profiles;
  final int extraCount;

  const ProfileGrid({
    super.key,
    required this.profiles,
    required this.extraCount,
  });

  @override
  Widget build(BuildContext context) {
    double imageSize = 45;
    double fontSize = 10;
    int maxProfilesToShow = 7;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 15,
          runSpacing: 10,
          alignment: WrapAlignment.start,
          children: [
            for (int i = 0;
                i <
                    (profiles.length > maxProfilesToShow
                        ? maxProfilesToShow
                        : profiles.length);
                i++)
              buildProfile(profiles[i], imageSize, fontSize),
            if (profiles.length > maxProfilesToShow)
              buildExtraProfilesButton(extraCount, imageSize),
          ],
        ),
      ],
    );
  }

  Widget buildProfile(
      Map<String, String> profile, double imageSize, double fontSize) {
    bool isSpeaker = profile["role"] == "Speaker";

    return Column(
      children: [
        Stack(
          children: [
            ClipOval(
              child: Image.asset(
                profile["image"] ?? "assets/default_avatar.png",
                height: imageSize,
                width: imageSize,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.person,
                  size: imageSize,
                  color: Colors.grey,
                ),
              ),
            ),
            Positioned(
              bottom: 2,
              right: 2,
              child: Icon(
                Icons.mic,
                size: imageSize * 0.3,
                color: isSpeaker ? Colors.orangeAccent : Colors.blue,
              ),
            ),
          ],
        ),
        SizedBox(height: 4),
        Text(
          profile["name"] ?? "Unknown",
          style: TextStyle(color: Colors.white, fontSize: fontSize),
        ),
        Text(
          profile["role"] ?? "Guest",
          style: TextStyle(
            color: isSpeaker ? Colors.orangeAccent : Colors.grey[400],
            fontSize: fontSize * 0.9,
          ),
        ),
      ],
    );
  }

  Widget buildExtraProfilesButton(int extraCount, double size) {
    return Container(
      width: size,
      height: size,
      decoration:
          BoxDecoration(shape: BoxShape.circle, color: AppColors.typingColor),
      alignment: Alignment.center,
      child: Text(
        "+$extraCount",
        style: TextStyle(
          color: AppColors.white,
          fontSize: size * 0.3,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
