import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/constants/models/post_model.dart';
import 'package:chat_app/controller/post_controller.dart';
import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/services/appwrite/user_profile_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PostCard extends StatelessWidget {
  final PostModel post;
  final double screenWidth;

  const PostCard({super.key, required this.post, required this.screenWidth});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
        PostController(post.likes, post.comments, post.shares),
        tag: post.id.toString());

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundImage: post.profileImage.isEmpty
                ? AssetImage("assets/jpg/profile.jpg")
                : NetworkImage(
                    UserProfileService.getImageUrl(post.profileImage)),
            radius: screenWidth * 0.07,
          ),
          SizedBox(width: screenWidth * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.username,
                  style: TextStyle(
                    color: AppColors.typingColor,
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  post.handle,
                  style: TextStyle(
                    color: AppColors.grey,
                    fontSize: screenWidth * 0.035,
                  ),
                ),
                SizedBox(height: screenWidth * 0.03),
                Text(
                  post.content,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: screenWidth * 0.04,
                  ),
                ),
                // if (post.postImage != null) ...[
                //   SizedBox(height: screenWidth * 0.03),
                //   ClipRRect(
                //     borderRadius: BorderRadius.circular(10),
                //     child: Image.asset(
                //       post.postImage!,
                //       width: double.infinity,
                //       fit: BoxFit.cover,
                //     ),
                //   ),
                // ],
                SizedBox(height: screenWidth * 0.03),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _iconWithText(
                      Icons.thumb_up_alt,
                      controller.likes,
                      controller.likePost,
                      controller.isLiked,
                    ),
                    // SizedBox(width: screenWidth * 0.04),
                    // _iconWithText(
                    //   Icons.message_outlined,
                    //   controller.comments,
                    //   controller.commentPost,
                    // ),
                    // SizedBox(width: screenWidth * 0.04),
                    // _iconWithText(
                    //   Icons.share,
                    //   controller.shares,
                    //   controller.sharePost,
                    // ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconWithText(
    IconData icon,
    RxInt count,
    VoidCallback onTap, [
    RxBool? isLiked,
  ]) {
    return Obx(() => Container(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.025,
            vertical: screenWidth * 0.01,
          ),
          decoration: BoxDecoration(
            color: Colors.grey[800],
            borderRadius: BorderRadius.circular(20),
          ),
          child: GestureDetector(
            onTap: onTap,
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isLiked != null && isLiked.value
                      ? AppColors.likeColor
                      : AppColors.white,
                  size: screenWidth * 0.045,
                ),
                SizedBox(width: screenWidth * 0.01),
                Text(
                  "${count.value}",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.04,
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
