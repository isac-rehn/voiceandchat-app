import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';

class AppwriteService {
  static final AppwriteService _instance = AppwriteService._internal();
  factory AppwriteService() => _instance;

  late Client client;
  late Account account;
  late Databases databases;
  late Storage storage;

  AppwriteService._internal() {
    client = Client()
        .setEndpoint(AppWriteConstant.BASE_URL)
        .setProject(AppWriteConstant.PROJECT_ID)
        .setSelfSigned(status: true);

    account = Account(client);
    databases = Databases(client);
    storage = Storage(client);
  }

  // // Register a new user
  // Future<User?> signUp(String email, String password) async {
  //   try {
  //     return await account.create(
  //       userId: ID.unique(),
  //       email: email,
  //       password: password,
  //     );
  //   } catch (e) {
  //     print('Signup Error: $e');
  //     return null;
  //   }
  // }

  // Login user
  Future<Session?> login(String email, String password) async {
    try {
      var session = await account.createEmailPasswordSession(
          email: email, password: password);

      setCurrentUser();
      return session;
    } catch (e) {
      print('Login Error: $e');
      return null;
    }
  }

  // Get current user
  Future<User?> getCurrentUser() async {
    try {
      return await account.get();
    } catch (e) {
      print('Get User Error: $e');
      return null;
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      await account.deleteSession(sessionId: 'current');
      AppWriteConstant.user = null;
    } catch (e) {
      print('Logout Error: $e');
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      final user = await account.get();
      AppWriteConstant.user = user;
      return user != null;
    } catch (e) {
      print('User is not logged in: $e');
      return false;
    }
  }

  Future<User?> signUp(String name, String email, String password) async {
    try {
      final user = await account.create(
        userId: ID.unique(),
        email: email,
        password: password,
      );

      if (user != null) {
        await databases.createDocument(
          databaseId: AppWriteConstant.DATABASEID,
          collectionId: '67f0352c002e1dda2c10',
          documentId: user.$id,
          data: {
            'userId': user.$id,
            'name': name,
            'email': email,
            'dob': "",
            'language': "",
            'image': ""
          },
        );
        return user;
      }
    } catch (e) {
      print('Signup Error: $e');
    }
    return null;
  }

  void setCurrentUser() async {
    AppWriteConstant.user = await getCurrentUser();
  }
}
