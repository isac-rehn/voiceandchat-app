class MessageModel {
  final String message;
  final String senderId;
  final String time;
  final bool isMedia;
  final String media;
  final String stateId;

  MessageModel({
    required this.message,
    required this.senderId,
    required this.time,
    required this.isMedia,
    required this.media,
    required this.stateId,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      message: json['message'] as String,
      senderId: json['senderid'] as String,
      time: json['time'] as String,
      isMedia: json['ismedia'] as bool,
      media: json['media'] as String,
      stateId: json['stateid'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'senderid': senderId,
      'time': time,
      'ismedia': isMedia,
      'media': media,
      'stateid': stateId,
    };
  }
}

class UserMessageModel {
  final String message;
  final String senderId;
  final String time;
  final bool isMedia;
  final String media;
  final String conversationId;

  UserMessageModel({
    required this.message,
    required this.senderId,
    required this.time,
    required this.isMedia,
    required this.media,
    required this.conversationId,
  });

  factory UserMessageModel.fromJson(Map<String, dynamic> json) {
    return UserMessageModel(
      message: json['text'] as String,
      senderId: json['senderid'] as String,
      time: json['timestamp'] as String,
      isMedia: json['ismedia'] as bool,
      media: json['media'] as String,
      conversationId: json['conversationid'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': message,
      'senderid': senderId,
      'timestamp': time,
      'ismedia': isMedia,
      'media': media,
      'conversationid': conversationId,
    };
  }
}
