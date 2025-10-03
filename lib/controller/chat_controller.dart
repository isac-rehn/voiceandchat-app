import 'package:appwrite/appwrite.dart';
import 'package:chat_app/models/message_model.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/views/main/chat_screen.dart';
import 'package:chat_app/views/widgets/chat_widget_private.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chat_app/constants/dummy_messages.dart';

class ChatController extends GetxController {
  var messages = <Map<String, String>>[].obs;
  var selectedChats = <int>{}.obs;
  final TextEditingController messageController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    Future.delayed(Duration.zero, () {});
  }

  bool checkBufferTime() {
    final now = DateTime.now();

    if (AppWriteConstant.lastPressedTime == null ||
        now.difference(AppWriteConstant.lastPressedTime!).inSeconds >=
            AppWriteConstant.msgBufferAllowed) {
      AppWriteConstant.lastPressedTime = now;

      return true;
    }
    return false;
  }

  void sendMessage(String text, String sender, {String? gif}) async {
    if (!checkBufferTime()) return;
    if (text.trim().isNotEmpty || gif != null) {
      var chat = MessageModel.fromJson({
        'message': text,
        'senderid': AppWriteConstant.user!.$id,
        'time': DateTime.now().millisecondsSinceEpoch.toString(),
        'ismedia': (gif ?? "").isNotEmpty ? true : false,
        'media': (gif ?? "").isNotEmpty ? gif : '',
        'stateid': AppWriteConstant.currentLocationState!.id,
      });
      await AppwriteService().databases.createDocument(
            databaseId: AppWriteConstant.DATABASEID,
            collectionId: AppWriteConstant.MESSAGES_COLLECTION_ID,
            documentId: ID.unique(),
            data: chat.toJson(),
          );
      print(chat);
      updateUserPoints();
    }
  }

  void sendMessagePrivate(String text, String conversationId) async {
    if (text.trim().isNotEmpty) {
      var chat = UserMessageModel.fromJson({
        'text': text,
        'senderid': AppWriteConstant.user!.$id,
        'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
        'ismedia': false,
        'media': '',
        'conversationid': conversationId,
      });
      await AppwriteService().databases.createDocument(
            databaseId: AppWriteConstant.DATABASEID,
            collectionId: AppWriteConstant.USER_MESSAGES_COLLECTION_ID,
            documentId: ID.unique(),
            data: chat.toJson(),
          );

      await AppwriteService().databases.updateDocument(
        databaseId: AppWriteConstant.DATABASEID,
        collectionId: AppWriteConstant.CONVERSAION_COLLECTION_ID,
        documentId: conversationId,
        data: {
          'lastmessage': text,
          'lastmessagetime': DateTime.now().millisecondsSinceEpoch.toString(),
        },
      );
      print(chat);
    }
  }

  String _currentTime(BuildContext context) {
    return TimeOfDay.now().format(context);
  }

  void toggleChatSelection(int index) {
    if (selectedChats.contains(index)) {
      selectedChats.remove(index);
    } else {
      selectedChats.add(index);
    }
  }

  void clearSelection() {
    selectedChats.clear();
  }

  bool isSelected(int index) {
    return selectedChats.contains(index);
  }

  String generatePairId(String userA, String userB) {
    final sorted = [userA, userB]..sort(); // ensures consistent order
    return '${sorted[0]}_${sorted[1]}';
  }

  Future<void> openOrCreateConversation(String selectedUserId) async {
    // final currentUserId = Appwrite.instance.account.get().$id;
    if (selectedUserId == AppWriteConstant.user!.$id) return;
    final pairId = generatePairId(AppWriteConstant.user!.$id, selectedUserId);

    final convs = await AppwriteService().databases.listDocuments(
      databaseId: AppWriteConstant.DATABASEID,
      collectionId: AppWriteConstant.CONVERSAION_COLLECTION_ID,
      queries: [
        Query.equal('pairid', pairId),
      ],
    );

    String conversationId;

    if (convs.documents.isNotEmpty) {
      conversationId = convs.documents.first.$id;
    } else {
      var id = ID.unique();
      final newConv = await AppwriteService().databases.createDocument(
        databaseId: AppWriteConstant.DATABASEID,
        collectionId: AppWriteConstant.CONVERSAION_COLLECTION_ID,
        documentId: id,
        data: {
          'participants': [AppWriteConstant.user!.$id, selectedUserId],
          'pairid': pairId,
          'id': id,
          'lastmessage': '',
          'lastmessagetime': null,
        },
      );
      conversationId = newConv.$id;
    }

    Get.to(() => PrivateChatWidget(
          conversationID: conversationId,
        ));

    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (_) => ConversationPage(conversationId: conversationId),
    //   ),
    // );
  }

  Future<void> updateUserPoints() async {
    try {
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
        await AppwriteService().databases.updateDocument(
          databaseId: AppWriteConstant.DATABASEID,
          collectionId: AppWriteConstant.POINTS_COLLECTION_ID,
          documentId: doc.$id,
          data: {
            'points': currentPoints + 10,
          },
        );
      } else {
        await AppwriteService().databases.createDocument(
          databaseId: AppWriteConstant.DATABASEID,
          collectionId: AppWriteConstant.POINTS_COLLECTION_ID,
          documentId: ID.unique(),
          data: {
            'userid': userId,
            'points': 20,
            'profilepic': AppWriteConstant.userProfile!.imageUrl,
            'username': AppWriteConstant.userProfile!.name
          },
        );
      }
    } catch (e) {
      print('Error: $e');
    }
  }
}
