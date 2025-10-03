import 'package:appwrite/appwrite.dart';
import 'package:chat_app/constants/app_colors.dart' show AppColors;
import 'package:chat_app/controller/chat_controller.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/services/web_tokes.dart';
import 'package:chat_app/views/widgets/chat_messages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:livekit_client/livekit_client.dart';

import 'package:chat_app/models/message_model.dart';

// import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';

class ChatWidget extends StatefulWidget {
  ChatWidget({super.key});

  @override
  State<ChatWidget> createState() => _ChatWidgetState();
}

class _ChatWidgetState extends State<ChatWidget> {
  final ChatController controller = Get.put(ChatController());
  bool isconnected = false;

  var messages = <MessageModel>[].obs;

  final Realtime _realtime = Realtime(AppwriteService().client);
  late RealtimeSubscription _subscription;

  bool isMicEnabled = false;

  void subscribeToMessages(String collectionId, String databaseId) async {
    final res = await AppwriteService().databases.listDocuments(
      databaseId: AppWriteConstant.DATABASEID,
      collectionId: AppWriteConstant.MESSAGES_COLLECTION_ID,
      queries: [
        // Query.orderAsc('timestamp'),
        Query.equal('stateid', AppWriteConstant.currentLocationState!.id),
      ],
    );

    messages.value =
        res.documents.map((doc) => MessageModel.fromJson(doc.data)).toList();
    messages.value = messages.reversed.toList();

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

        messages.insert(0, MessageModel.fromJson(newMessage));

        // Optionally sort messages by timestamp
        //  messages.sort((a, b) => a["time"].compareTo(b["time"]));
      }
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    subscribeToMessages(
        AppWriteConstant.MESSAGES_COLLECTION_ID, AppWriteConstant.DATABASEID);
    initRoom();
  }

  var roomOptions;
  Room? room;

  void initRoom() async {
    roomOptions = RoomOptions(
      adaptiveStream: true,
      dynacast: true,

      // ... your room options

      defaultAudioCaptureOptions: const AudioCaptureOptions(), // just audio
    );
    var token = await generateToken(AppWriteConstant.currentLocationState!.name,
        AppWriteConstant.user!.name);
    if (token != null) {
      room = Room(roomOptions: roomOptions);

      await room!
          .prepareConnection("wss://voicechat-ungz7d9m.livekit.cloud", token);

      await room!.connect(
        "wss://voicechat-ungz7d9m.livekit.cloud",
        token,
      );

      try {
        await room!.localParticipant!.setCameraEnabled(false);
        await room!.localParticipant!.setMicrophoneEnabled(false);
        //room.localParticipant!.isMicrophoneEnabled();
      } catch (error) {
        print('Could not publish video, error: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double screenWidth = constraints.maxWidth;

        return Column(
          children: [
            if (room != null)
              Column(
                children: room!.remoteParticipants.values.map((participant) {
                  return ListTile(
                    title: Text(participant.identity),
                    subtitle: Text(participant.isSpeaking ? 'Speaking...' : ''),
                    trailing: Icon(
                      participant.isSpeaking
                          ? Icons.volume_up
                          : Icons.volume_mute,
                    ),
                  );
                }).toList(),
              ),
            GestureDetector(
              onTap: () async {
                if (room != null) {
                  setState(() {
                    isMicEnabled = !isMicEnabled;
                    room!.localParticipant!.setMicrophoneEnabled(isMicEnabled);
                  });
                }
              },
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 30),
                child: Icon(
                  isMicEnabled ? Icons.mic : Icons.mic_off,
                  size: 45,
                  color: Colors.white,
                ),
              ),
            ),
            Expanded(
              child: Obx(
                () => ListView.builder(
                  padding: EdgeInsets.all(screenWidth * 0.02),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    var message = messages[index];
                    bool isUser =
                        message.senderId == AppWriteConstant.user!.$id;

                    return GestureDetector(
                      onTap: () {
                        controller.openOrCreateConversation(message.senderId);
                      },
                      child: ChatMessage(
                        message: message.message,
                        time: message.time,
                        isUser: isUser,
                        avatarUrl: "assets/jpg/profile.jpg",
                        screenWidth: screenWidth,
                        media: message.media,
                      ),
                    );
                  },
                ),
              ),
            ),
            _buildInputField(context, screenWidth, () {
              _showStickerPicker(context, (v) {
                controller.sendMessage(
                    controller.messageController.text, "user",
                    gif: v);
              });
            }),
          ],
        );
      },
    );
  }

  void _showStickerPicker(
      BuildContext context, Function(String) onStickerSelected) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final stikers = [
          'assets/stikers/awkward-black.gif',
          'assets/stikers/chad-ochocinco-chad-johnson.gif',
          'assets/stikers/cowboys-cowboy.gif',
          'assets/stikers/elpri.gif',
          'assets/stikers/epic-facepalm.gif',
          'assets/stikers/ew-nope.gif',
          'assets/stikers/good-morning-good-morning-happy-friday.gif',
          'assets/stikers/has-bulla.gif',
          'assets/stikers/hasbulla.gif',
          'assets/stikers/laughing-baby.gif',
          'assets/stikers/look-stare.gif',
          'assets/stikers/monkey-laught.gif',
          'assets/stikers/non.gif',
          'assets/stikers/wide-eyes-nodding.gif',
        ];

        return GridView.builder(
          padding: EdgeInsets.all(8),
          itemCount: stikers.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                Navigator.pop(context);
                onStickerSelected(stikers[index]); // Return selected GIF path
              },
              child: Image.asset(stikers[index]),
            );
          },
        );
      },
    );
  }

  Widget _buildInputField(
      BuildContext context, double screenWidth, Function ontap) {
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
                suffixIcon: GestureDetector(
                  onTap: () {
                    if (AppWriteConstant.isFreePlan) {
                      Get.snackbar(
                        "Information",
                        "Stickers Not Allowed in free plan",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor:
                            const Color.fromARGB(255, 218, 160, 83),
                        colorText: Colors.black,
                      );
                    } else {
                      ontap();
                    }
                  },
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: screenWidth * 0.01),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon(Icons.camera_alt,
                        //     color: Colors.grey, size: screenWidth * 0.07),
                        // SizedBox(width: screenWidth * 0.03),
                        Icon(Icons.emoji_flags,
                            color: Colors.grey, size: screenWidth * 0.07),
                        SizedBox(width: screenWidth * 0.03),
                      ],
                    ),
                  ),
                ),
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
                controller.sendMessage(
                    controller.messageController.text, "user");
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
