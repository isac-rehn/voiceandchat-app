class PostModel {
  final String id;
  final String username;
  final String handle;
  final String profileImage;
  final String content;
  final String? postImage;
  final int likes;
  final int comments;
  final int shares;

  PostModel({
    required this.id,
    required this.username,
    required this.handle,
    required this.profileImage,
    required this.content,
    this.postImage,
    required this.likes,
    required this.comments,
    required this.shares,
  });

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'],
      username: map['username'],
      handle: map['handle'],
      profileImage: map['profileimage'],
      content: map['content'],
      postImage: map['postimage'],
      likes: map['like'],
      comments: map['comment'],
      shares: map['share'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'handle': handle,
      'profileimage': profileImage,
      'content': content,
      'postimage': postImage,
      'like': likes,
      'comment': comments,
      'share': shares,
    };
  }
}
