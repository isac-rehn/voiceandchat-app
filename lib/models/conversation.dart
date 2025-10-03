class Conversation {
  final String id;
  final List<String> participants;
  final String lastMessage;
  final String pairtId;
  final String? lastMessageTime;

  Conversation(
      {required this.id,
      required this.participants,
      required this.lastMessage,
      required this.lastMessageTime,
      required this.pairtId});

  factory Conversation.fromMap(Map<String, dynamic> map) {
    return Conversation(
        id: map['id'],
        pairtId: map['pairid'],
        participants: List<String>.from(map['participants']),
        lastMessage: map['lastmessage'] ?? '',
        lastMessageTime: map['lastmessagetime'] ?? "");
  }
}
