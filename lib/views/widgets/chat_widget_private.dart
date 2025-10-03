import 'package:appwrite/appwrite.dart';
import 'package:chat_app/constants/app_colors.dart' show AppColors;
import 'package:chat_app/controller/chat_controller.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/services/web_tokes.dart';
import 'package:chat_app/views/widgets/chat_appbar.dart';
import 'package:chat_app/views/widgets/chat_messages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:chat_app/models/message_model.dart';

// import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';

class PrivateChatWidget extends StatefulWidget {
  String conversationID;
  PrivateChatWidget({super.key, required this.conversationID});

  @override
  State<PrivateChatWidget> createState() => _PrivateChatWidgetState();
}

class _PrivateChatWidgetState extends State<PrivateChatWidget> {
  final ChatController controller = Get.put(ChatController());
  bool isconnected = false;

  var messages = <UserMessageModel>[].obs;

  final Realtime _realtime = Realtime(AppwriteService().client);
  late RealtimeSubscription _subscription;

  void subscribeToMessages(String collectionId, String databaseId) async {
    final res = await AppwriteService().databases.listDocuments(
      databaseId: AppWriteConstant.DATABASEID,
      collectionId: AppWriteConstant.USER_MESSAGES_COLLECTION_ID,
      queries: [
        // Query.orderAsc('timestamp'),
        Query.equal('conversationid', widget.conversationID),
      ],
    );

    messages.value = res.documents
        .map((doc) => UserMessageModel.fromJson(doc.data))
        .toList();

    _subscription = _realtime.subscribe(
        ['databases.$databaseId.collections.$collectionId.documents']);

    _subscription.stream.listen((event) {
      if (event.events
          .contains('databases.*.collections.*.documents.*.create')) {
        final newMessage = event.payload;

        // Assuming messages is a RxList or you're using setState
        // messages.add({
        //   "text": newMessage["message"],
        //   "time": newMessage["timestamp"],
        //   "senderid": newMessage["senderId"],
        // });
        if (newMessage['conversationid'] == widget.conversationID) {
          messages.add(UserMessageModel.fromJson(newMessage));
        }

        // Optionally sort messages by timestamp
        //  messages.sort((a, b) => a["time"].compareTo(b["time"]));
      }
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    subscribeToMessages(AppWriteConstant.USER_MESSAGES_COLLECTION_ID,
        AppWriteConstant.DATABASEID);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ChatAppbar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              double screenWidth = constraints.maxWidth;

              return Column(
                children: [
                  //             GestureDetector(
                  //               onTap: () async {
                  //                 final roomOptions = RoomOptions(
                  //                   adaptiveStream: true,
                  //                   dynacast: true,
                  //                   // ... your room options
                  //                 );
                  //                 var token = generateToken("myinitroom", "irfankhan");
                  //                 final room = Room(roomOptions: roomOptions);

                  //                 await room.prepareConnection(
                  //                     "wss://voicechat-ungz7d9m.livekit.cloud", token);

                  //                 await room.connect(
                  //                   "wss://voicechat-ungz7d9m.livekit.cloud",
                  //                   token,
                  //                 );

                  //                 try {
                  //                   await room.localParticipant!.setCameraEnabled(true);
                  //                 } catch (error) {
                  //                   print('Could not publish video, error: $error');
                  //                 }

                  // //await room.localParticipant.setMicrophoneEnabled(true);
                  //               },
                  //               child: Container(
                  //                 margin: EdgeInsets.symmetric(vertical: 30),
                  //                 child: Icon(
                  //                   Icons.call,
                  //                   size: 45,
                  //                   color: Colors.white,
                  //                 ),
                  //               ),
                  //             ),

                  Expanded(
                    child: Obx(
                      () => ListView.builder(
                        padding: EdgeInsets.all(screenWidth * 0.02),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          var message = messages[index];
                          bool isUser =
                              message.senderId == AppWriteConstant.user!.$id;

                          return ChatMessage(
                            message: message.message,
                            time: message.time,
                            isUser: isUser,
                            avatarUrl: "assets/jpg/profile.jpg",
                            screenWidth: screenWidth,
                          );
                        },
                      ),
                    ),
                  ),
                  _buildInputField(context, screenWidth),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(BuildContext context, double screenWidth) {
    return Padding(
      padding: EdgeInsets.all(screenWidth * 0.02),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller:
                  controller.messageController, // ✅ Use existing controller
              style: const TextStyle(color: AppColors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.messageColor,
                hintText: "Type a message",
                hintStyle: const TextStyle(color: AppColors.grey),
                // prefixIcon: Padding(
                //   padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
                //   child: Icon(Icons.emoji_emotions_outlined,
                //       color: Colors.grey, size: screenWidth * 0.07),
                // ),
                // suffixIcon: Padding(
                //   padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.01),
                //   child: Row(
                //     mainAxisSize: MainAxisSize.min,
                //     children: [
                //       Icon(Icons.camera_alt,
                //           color: Colors.grey, size: screenWidth * 0.07),
                //       SizedBox(width: screenWidth * 0.03),
                //       Icon(Icons.mic,
                //           color: Colors.grey, size: screenWidth * 0.07),
                //       SizedBox(width: screenWidth * 0.03),
                //     ],
                //   ),
                // ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(width: screenWidth * 0.02),
          GestureDetector(
            onTap: () {
              if (controller.messageController.text.trim().isNotEmpty) {
                controller.sendMessagePrivate(
                    controller.messageController.text, widget.conversationID);
                controller.messageController.clear();
              }
            },
            child: CircleAvatar(
              radius: screenWidth * 0.06,
              backgroundColor: AppColors.primaryBlue,
              child: Icon(
                Icons.send,
                color: AppColors.white,
                size: screenWidth * 0.05,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
