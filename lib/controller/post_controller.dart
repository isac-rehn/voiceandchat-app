import 'package:get/get.dart';

class PostController extends GetxController {
  RxInt likes;
  RxInt comments;
  RxInt shares;
  RxBool isLiked = false.obs;

  PostController(int initialLikes, int initialComments, int initialShares)
      : likes = initialLikes.obs,
        comments = initialComments.obs,
        shares = initialShares.obs;

  void likePost() {
    if (isLiked.value) {
      likes.value--;
    } else {
      likes.value++;
    }
    isLiked.value = !isLiked.value;
  }

  void commentPost() => comments.value++;
  void sharePost() => shares.value++;
}
