import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'dart:io';

import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';

class UserProfileService {
  final Databases databases = AppwriteService().databases;
  final Storage storage = AppwriteService().storage;

  //UserProfileService({required this.databases, required this.storage});

  Future<String?> uploadImage(File imageFile) async {
    final result = await storage.createFile(
      bucketId: AppWriteConstant.BUCKET_ID,
      fileId: ID.unique(),
      file: InputFile.fromPath(path: imageFile.path),
    );
    return result.$id; // Store this fileId as imageUrl
  }

  Future<void> updateUserProfile(UserProfile profile, {File? imageFile}) async {
    String? imageId;
    if (imageFile != null) {
      imageId = await uploadImage(imageFile);
    }

    final dataToUpdate = profile.toMap();
    if (imageId != null) {
      dataToUpdate['image'] = imageId;
    }

    await databases.updateDocument(
      databaseId: AppWriteConstant.DATABASEID,
      collectionId: AppWriteConstant.USER_COLLECTION_ID,
      documentId: profile.id,
      data: dataToUpdate,
    );
  }

  Future<UserProfile> fetchUserProfile(String documentId) async {
    final doc = await databases.getDocument(
      databaseId: AppWriteConstant.DATABASEID,
      collectionId: AppWriteConstant.USER_COLLECTION_ID,
      documentId: documentId,
    );
    return UserProfile.fromMap(doc.$id, doc.data);
  }

  static String getImageUrl(String imageId) {
    if (imageId.isEmpty) return "";
    return '${AppWriteConstant.BASE_URL}/storage/buckets/${AppWriteConstant.BUCKET_ID}/files/$imageId/view?project=${AppWriteConstant.PROJECT_ID}&mode=admin';
  }
}
