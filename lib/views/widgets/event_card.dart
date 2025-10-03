import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/services/appwrite/user_profile_service.dart';
import 'package:chat_app/utils/common_utils.dart';
import 'package:flutter/material.dart';

class EventCard extends StatelessWidget {
  final Map<String, String> event;
  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.015,
        vertical: screenHeight * 0.01,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.messageColor,
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
          boxShadow: [
            BoxShadow(
              color: AppColors.grey,
              blurRadius: screenWidth * 0.005,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.015),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    child: event['image'] == 'none'
                        ? Image.asset("assets/pngs/user.png")
                        : Image.network(
                            UserProfileService.getImageUrl(event['image']!),
                            fit: BoxFit.cover,
                          ),
                  ),
                  Positioned(
                    top: screenHeight * 0.005,
                    left: screenWidth * 0.02,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.001,
                        horizontal: screenWidth * 0.02,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(screenWidth * 0.02),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            getMonthName(event["date"]!),
                            style: TextStyle(
                              fontSize: screenWidth * 0.03,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          Text(
                            getDay(event["date"]!),
                            style: TextStyle(
                              fontSize: screenWidth * 0.04,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                event['title']!,
                style: TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: screenWidth * 0.03,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Icon(
                    Icons.location_pin,
                    color: AppColors.white,
                    size: screenWidth * 0.04,
                  ),
                  SizedBox(width: screenWidth * 0.01),
                  Expanded(
                    child: Text(
                      event['location']!,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth * 0.02,
                      ),
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  )
                ],
              ),
              SizedBox(height: screenHeight * 0.01),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(
                    Icons.access_time,
                    size: screenWidth * 0.04,
                    color: Colors.white70,
                  ),
                  SizedBox(width: screenWidth * 0.01),
                  Text(
                    event['time']!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: screenWidth * 0.02,
                    ),
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
