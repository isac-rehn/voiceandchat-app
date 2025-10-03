import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

class StatesListScreen extends StatefulWidget {
  const StatesListScreen({super.key});

  @override
  State<StatesListScreen> createState() => _StatesListScreenState();
}

class _StatesListScreenState extends State<StatesListScreen> {
  List<models.Document> states = [];

  @override
  void initState() {
    super.initState();
    fetchStates();
  }

  Future<void> fetchStates() async {
    try {
      final result = await AppwriteService().databases.listDocuments(
            databaseId: AppWriteConstant.DATABASEID,
            collectionId: AppWriteConstant.STATE_COLLECTION_ID,
          );
      setState(() {
        states = result.documents;
      });
    } catch (e) {
      print('Error fetching states: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('List of States')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: states.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('ID')),
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Code')),
                  ],
                  rows: states.map((doc) {
                    final data = doc.data;
                    return DataRow(
                      cells: [
                        DataCell(Text(data['id'] ?? '')),
                        DataCell(Text(data['name'] ?? '')),
                        DataCell(Text(data['code'] ?? '')),
                      ],
                    );
                  }).toList(),
                ),
              ),
      ),
    );
  }
}
