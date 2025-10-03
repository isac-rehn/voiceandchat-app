import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:flutter/material.dart';
import 'package:appwrite/models.dart' as models;

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  List<models.Document> users = [];
  List<models.Document> plans = [];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    final usersResult = await AppwriteService().databases.listDocuments(
        databaseId: AppWriteConstant.DATABASEID,
        collectionId: AppWriteConstant.USER_COLLECTION_ID);

    final plansResult = await AppwriteService().databases.listDocuments(
          databaseId: AppWriteConstant.DATABASEID,
          collectionId: AppWriteConstant.PLANS_COLLECTION_ID,
        );

    setState(() {
      users = usersResult.documents;
      plans = plansResult.documents;
    });
  }

  Future<void> updateUser({
    required String docId,
    required bool isActive,
    required String planId,
  }) async {
    try {
      await AppwriteService().databases.updateDocument(
        databaseId: AppWriteConstant.DATABASEID,
        collectionId: AppWriteConstant.USER_COLLECTION_ID,
        documentId: docId,
        data: {
          'isactive': isActive.toString(),
          'planid': planId,
        },
      );
      print(isActive);
      print(planId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User updated")),
      );
      fetchData(); // Refresh list
    } catch (e) {
      print('Error updating user: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Profile')),
            DataColumn(label: Text('Email')),
            DataColumn(label: Text('Active')),
            DataColumn(label: Text('Plan')),
            DataColumn(label: Text('Action')),
          ],
          rows: users.map((user) {
            final userData = user.data;
            bool isActive =
                userData['isactive'] == true || userData['isactive'] == 'true';
            String selectedPlanId = userData['planid'] ?? '';
            TextEditingController emailCtrl =
                TextEditingController(text: userData['name']);

            return DataRow(cells: [
              DataCell(
                Row(
                  children: [
                    CircleAvatar(
                      backgroundImage: NetworkImage(userData['image'] ?? ''),
                      radius: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(userData['name'] ?? ''),
                  ],
                ),
              ),
              DataCell(Text(userData['name'] ?? '')),
              DataCell(
                Switch(
                  value: isActive,
                  onChanged: (val) {
                    setState(() {
                      // isActive = val;
                      userData['isactive'] = val;
                    });
                  },
                ),
              ),
              //DataCell(Text(plans[0].data['title'])),
              DataCell(
                DropdownButton<String>(
                  value: selectedPlanId,
                  items: plans.map((plan) {
                    return DropdownMenuItem<String>(
                      value: plan.data['id'],
                      child: Text(plan.data['title']),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      //selectedPlanId = val!;
                      userData['planid'] = val;
                    });
                  },
                ),
              ),
              DataCell(
                ElevatedButton(
                  child: const Text("Update"),
                  onPressed: () => updateUser(
                    docId: user.$id,
                    isActive: isActive,
                    planId: selectedPlanId,
                  ),
                ),
              ),
            ]);
          }).toList(),
        ),
      ),
    );
  }
}
