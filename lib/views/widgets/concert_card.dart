import 'package:chat_app/constants/app_colors.dart';
import 'package:flutter/material.dart';

class ConcertCard extends StatelessWidget {
  final String imageUrl;
  final String eventName;
  final String date;
  final String month;

  const ConcertCard({
    super.key,
    required this.imageUrl,
    required this.eventName,
    required this.date,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double imageHeight = screenWidth * 0.3;
    double fontSize = screenWidth * 0.04;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          Image.network(
            imageUrl,
            width: double.infinity,
            height: imageHeight,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: screenWidth * 0.02),
              decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: AppColors.primaryBlue.withOpacity(0.8),
              ),
              alignment: Alignment.center,
              child: Text(
                eventName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: screenWidth * 0.015,
                horizontal: screenWidth * 0.03,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    month,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize * 0.6,
                    ),
                  ),
                  Text(
                    date,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize * 0.8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
