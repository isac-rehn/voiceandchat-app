import 'package:appwrite/appwrite.dart';
import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/constants/models/chat_items.dart';
import 'package:chat_app/constants/private_chat_data.dart';
import 'package:chat_app/controller/chat_controller.dart';
import 'package:chat_app/models/conversation.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/views/widgets/chat_tiles.dart';
import 'package:chat_app/views/widgets/chat_widget_private.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PrivateChatScreen extends StatefulWidget {
  PrivateChatScreen({super.key});

  @override
  State<PrivateChatScreen> createState() => _PrivateChatScreenState();
}

class _PrivateChatScreenState extends State<PrivateChatScreen> {
  var list = <Conversation>[].obs;
  Future<void> getMessages() async {
    final inboxConversations = await AppwriteService().databases.listDocuments(
      databaseId: AppWriteConstant.DATABASEID,
      collectionId: AppWriteConstant.CONVERSAION_COLLECTION_ID,
      queries: [
        Query.contains('participants', AppWriteConstant.user!.$id),
        // Query.orderDesc('lastMessageTime'),
      ],
    );

    list.value = inboxConversations.documents
        .map((doc) => Conversation.fromMap(doc.data))
        .toList();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    getMessages();
  }

  @override
  Widget build(BuildContext context) {
    final ChatController chatController = Get.put(ChatController());
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () {
          chatController.clearSelection();
        },
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.02,
                  vertical: screenHeight * 0.005),
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
              child: TextField(
                style: TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(
                      left: screenWidth * 0.02,
                    ),
                    child: Icon(Icons.search, color: AppColors.white, size: 20),
                  ),
                  hintText: "Search",
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                  filled: true,
                  fillColor: Colors.grey[900],
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                      vertical: screenHeight * 0.01,
                      horizontal: screenWidth * 0.02),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Expanded(child: Obx(
              () {
                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    return Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Get.to(() => PrivateChatWidget(
                                  conversationID: list[index].id,
                                ));
                          },
                          child: ChatTile(
                            senderid: list[index].participants.first ==
                                    AppWriteConstant.user!.$id
                                ? list[index].participants[1]
                                : list[index].participants[0],
                            chat: ChatItem(
                                name: "User",
                                message: list[index].lastMessage,
                                time: list[index].lastMessageTime ?? "",
                                unreadCount: 0,
                                isTyping: false,
                                isSelected: false,
                                avatar: "assets/jpg/profile.jpg",
                                messageStatus: MessageStatus.sent),
                            screenWidth: screenWidth,
                            index: index,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.005),
                      ],
                    );
                  },
                );
              },
            )),
          ],
        ),
      ),
    );
  }
}
