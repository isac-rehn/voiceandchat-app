import 'package:appwrite/appwrite.dart';
import 'package:chat_app/constants/models/post_model.dart';
import 'package:chat_app/constants/post_data.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/views/widgets/post_card.dart';
import 'package:flutter/material.dart';

class SocialFeedScreen extends StatefulWidget {
  const SocialFeedScreen({super.key});

  @override
  State<SocialFeedScreen> createState() => _SocialFeedScreenState();
}

class _SocialFeedScreenState extends State<SocialFeedScreen> {
  TextEditingController textEditingController = TextEditingController();
  List<PostModel> list = [];
  bool isloading = false;

  Future<void> addPost(PostModel post) async {
    try {
      await AppwriteService().databases.createDocument(
            databaseId: AppWriteConstant.DATABASEID,
            collectionId: AppWriteConstant.POST_COLLECTION_ID,
            documentId: post.id,
            data: post.toMap(),
          );
    } catch (e) {
      print('Error adding post: $e');
    }
  }

  Future<void> fetchPosts() async {
    List<PostModel> posts = [];

    setState(() {
      isloading = true;
    });

    try {
      final response = await AppwriteService().databases.listDocuments(
            databaseId: AppWriteConstant.DATABASEID,
            collectionId: AppWriteConstant.POST_COLLECTION_ID,
          );

      posts =
          response.documents.map((doc) => PostModel.fromMap(doc.data)).toList();
    } catch (e) {
      print('Error fetching posts: $e');
    }
    setState(() {
      isloading = false;
      list = posts;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.05,
          vertical: screenHeight * 0.02,
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: screenHeight * 0.02),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextField(
                        controller: textEditingController,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "What's on your mind?",
                          hintStyle: TextStyle(color: Colors.grey[600]),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () async {
                      if (textEditingController.text.isNotEmpty) {
                        await addPost(PostModel(
                            id: ID.unique(),
                            username: AppWriteConstant.userProfile!.name,
                            handle: AppWriteConstant.userProfile!.name,
                            profileImage:
                                AppWriteConstant.userProfile!.imageUrl ?? "",
                            postImage: "",
                            content: textEditingController.text,
                            likes: 0,
                            comments: 0,
                            shares: 0));
                        textEditingController.text = "";

                        fetchPosts();
                      }
                    },
                    child: Icon(Icons.send, color: Colors.green, size: 28),
                  ),
                ],
              ),
            ),
            isloading
                ? Center(
                    child: CircularProgressIndicator(),
                  )
                : list.isEmpty
                    ? Center(
                        child: Text(
                          "No Post yet!",
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                    : Column(
                        children: list.map((post) {
                          return Column(
                            children: [
                              PostCard(post: post, screenWidth: screenWidth),
                              SizedBox(height: screenHeight * 0.02),
                            ],
                          );
                        }).toList(),
                      ),
          ],
        ),
      ),
    );
  }
}
