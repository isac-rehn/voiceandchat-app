import 'package:appwrite/models.dart' as models;
import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/constants/subcription_plan_data.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/views/widgets/custom_appbar.dart';
import 'package:chat_app/views/widgets/plan_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubscriptionController extends GetxController {
  var selectedPlan = 0.obs;

  void selectPlan(int index) {
    selectedPlan.value = index;
  }
}

class SubscriptionScreen extends StatefulWidget {
  SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final SubscriptionController controller = Get.put(SubscriptionController());
  List<models.Document> plans = [];

  @override
  void initState() {
    super.initState();
    fetchPlans();
  }

  Future<void> fetchPlans() async {
    final result = await AppwriteService().databases.listDocuments(
          databaseId: AppWriteConstant.DATABASEID,
          collectionId: AppWriteConstant.PLANS_COLLECTION_ID,
        );

    setState(() {
      plans = result.documents;
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: CustomAppBar(title: 'Choose Your Plan'),
      body: plans.isEmpty
          ? Center(
              child: CircularProgressIndicator(),
            )
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: ListView.builder(
                itemCount: plans.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => controller.selectPlan(index),
                    child: Obx(() {
                      bool isSelected = controller.selectedPlan.value == index;
                      if (AppWriteConstant.userProfile != null) {
                        isSelected = plans[index].data['id'] ==
                            AppWriteConstant.userProfile!.planid;
                      }

                      return Container(
                        margin: EdgeInsets.only(
                          bottom: screenHeight * 0.02,
                          top: index == 0 ? screenHeight * 0.02 : 0,
                        ),
                        padding: EdgeInsets.all(screenWidth * 0.05),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryBlue
                              : AppColors.messageColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plans[index].data["title"],
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: screenWidth * 0.06,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.005),
                            Text(
                              plans[index].data["price"] +
                                  "/" +
                                  plans[index].data["type"],
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: screenWidth * 0.05,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.015),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: screenWidth * 0.05,
                                  height: screenWidth * 0.05,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[800],
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check,
                                    color: AppColors.white,
                                    size: screenWidth * 0.03,
                                  ),
                                ),
                                SizedBox(width: screenWidth * 0.02),
                                Expanded(
                                  child: Text(
                                    plans[index].data["description"],
                                    //[featureIndex],
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: screenWidth * 0.035,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),

                            // Column(
                            //   crossAxisAlignment: CrossAxisAlignment.start,
                            //   children: List.generate(
                            //     plans[index].data["features"].length,
                            //     (featureIndex) => Padding(
                            //       padding: EdgeInsets.only(
                            //           bottom: screenHeight * 0.01),
                            //       child:
                            // Row(
                            //         crossAxisAlignment:
                            //             CrossAxisAlignment.center,
                            //         children: [
                            //           Container(
                            //             width: screenWidth * 0.05,
                            //             height: screenWidth * 0.05,
                            //             decoration: BoxDecoration(
                            //               color: Colors.grey[800],
                            //               shape: BoxShape.circle,
                            //             ),
                            //             child: Icon(
                            //               Icons.check,
                            //               color: AppColors.white,
                            //               size: screenWidth * 0.03,
                            //             ),
                            //           ),
                            //           SizedBox(width: screenWidth * 0.02),
                            //           Expanded(
                            //             child: Text(
                            //               plans[index].data["features"]
                            //                   [featureIndex],
                            //               style: TextStyle(
                            //                 color: AppColors.white,
                            //                 fontSize: screenWidth * 0.035,
                            //               ),
                            //               maxLines: 2,
                            //               overflow: TextOverflow.ellipsis,
                            //             ),
                            //           ),
                            //         ],
                            //       ),
                            //     ),
                            //   ),
                            // ),

                            SizedBox(height: screenHeight * 0.01),
                            PlanButton(
                              isSelected: isSelected,
                              onPressed: () {},
                            ),
                          ],
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
    );
  }
}
