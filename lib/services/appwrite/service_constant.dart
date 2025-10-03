import 'package:appwrite/models.dart';
import 'package:chat_app/models/location_sate.dart';
import 'package:chat_app/models/user_model.dart';

class AppWriteConstant {
  static String BASE_URL = 'http://138.199.218.203/v1';

  static String PROJECT_ID = '67ee823a00378d6148f5';

  static String DATABASEID = '67f02b7400042efe9fb2';

  static String USER_COLLECTION_ID = '67f0352c002e1dda2c10';

  static String STATE_COLLECTION_ID = '67f2c5670015b0f9fa9c';

  static String MESSAGES_COLLECTION_ID = '67f2c6ec0035fc5ab1ae';

  static String CONVERSAION_COLLECTION_ID = '67f42ef200391b93e8b7';
  static String USER_MESSAGES_COLLECTION_ID = '67f42fe4001d9e771fd8';
  static String PLANS_COLLECTION_ID = '67f427030013bdefe6d1';

  static String Events_COLLECTION_ID = '6806048f002978004d7b';
  static String POST_COLLECTION_ID = '68273be4003cc9a31bec';
  static String POINTS_COLLECTION_ID = '68510bd30020047c8a5f';

  static String BUCKET_ID = '67f170dc00393c9df928';

  static User? user;
  static UserProfile? userProfile;
  static LocationState? currentLocationState;

  static DateTime? lastPressedTime;
  static DateTime? lastPostTime;

  static int msgBufferAllowed = 20;
  static int postAllowed = 2;
  static int minutesAllowed = 10;
  static bool isFreePlan = false;

  // static String BASE_URL_SSL = 'https://138.199.218.203/v1';
}
