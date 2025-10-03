import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

class SubscriptionPlansScreen extends StatefulWidget {
  const SubscriptionPlansScreen({super.key});

  @override
  State<SubscriptionPlansScreen> createState() =>
      _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  List<models.Document> plans = [];

  final _formKey = GlobalKey<FormState>();
  String? id,
      title,
      type,
      price,
      description,
      chatBuffer,
      minutes,
      posts,
      stickers;
  String? editingDocId;

  TextEditingController titleController = TextEditingController();
  TextEditingController typeController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  TextEditingController chatBufferController = TextEditingController();
  TextEditingController minutesController = TextEditingController();
  TextEditingController postController = TextEditingController();
  TextEditingController stickerController = TextEditingController();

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

  Future<void> addOrUpdatePlan() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final data = {
      'title': title!,
      'type': type!,
      'price': price!,
      'description': description!,
      'id': id ?? "",
      'chatbuffer': chatBuffer ?? "",
      'callminutes': minutes ?? "",
      'posts': posts ?? "",
      'stickers': stickers ?? ""
    };

    if (editingDocId != null) {
      await AppwriteService().databases.updateDocument(
            databaseId: AppWriteConstant.DATABASEID,
            collectionId: AppWriteConstant.PLANS_COLLECTION_ID,
            documentId: editingDocId!,
            data: data,
          );
    } else {
      data['id'] = ID.unique();
      await AppwriteService().databases.createDocument(
            databaseId: AppWriteConstant.DATABASEID,
            collectionId: AppWriteConstant.PLANS_COLLECTION_ID,
            documentId: data['id'] ?? ID.unique(),
            data: data,
          );
    }

    _formKey.currentState!.reset();
    editingDocId = null;
    titleController.text = descriptionController.text =
        priceController.text = typeController.text = "";
    fetchPlans();
  }

  Future<void> deletePlan(String docId, id) async {
    if (id == '0') return;
    await AppwriteService().databases.deleteDocument(
          databaseId: AppWriteConstant.DATABASEID,
          collectionId: AppWriteConstant.PLANS_COLLECTION_ID,
          documentId: docId,
        );
    fetchPlans();
  }

  void populateForm(models.Document doc) {
    final data = doc.data;
    if (data['id'] == '0') return;
    setState(() {
      id = data['id'];
      type = typeController.text = data['type'];
      price = priceController.text = data['price'];
      description = descriptionController.text = data['description'];
      title = titleController.text = data['title'];
      editingDocId = doc.$id;

      chatBuffer = chatBufferController.text = data['chatbuffer'] ?? "0";
      minutes = minutesController.text = data['callminutes'] ?? "0";
      posts = postController.text = data['posts'] ?? "0";
      stickers = stickerController.text = data['stickers'] ?? "0";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription Plans')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            /// ===== Form =====
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    // initialValue: title,
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                    onSaved: (val) => title = val,
                    validator: (val) => val!.isEmpty ? 'Enter Title' : null,

                    //enabled: editingDocId == null, // ID is not editable on edit
                  ),
                  TextFormField(
                    // initialValue: type,
                    controller: typeController,
                    decoration: const InputDecoration(labelText: 'Type'),
                    onSaved: (val) => type = val,
                    validator: (val) => val!.isEmpty ? 'Enter type' : null,
                  ),
                  TextFormField(
                    //initialValue: price,
                    controller: priceController,
                    decoration: const InputDecoration(labelText: 'Price'),
                    onSaved: (val) => price = val,
                    validator: (val) => val!.isEmpty ? 'Enter price' : null,
                  ),
                  TextFormField(
                    //initialValue: description,
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    onSaved: (val) => description = val,
                    validator: (val) =>
                        val!.isEmpty ? 'Enter description' : null,
                  ),
                  TextFormField(
                    //initialValue: price,
                    controller: chatBufferController,
                    decoration:
                        const InputDecoration(labelText: 'Chat Minutes'),
                    onSaved: (val) => chatBuffer = val,
                    validator: (val) => val!.isEmpty ? 'Chat Minutes' : null,
                  ),
                  TextFormField(
                    //initialValue: price,
                    controller: minutesController,
                    decoration:
                        const InputDecoration(labelText: 'Call Minutes'),
                    onSaved: (val) => minutes = val,
                    validator: (val) => val!.isEmpty ? 'Call Minutes' : null,
                  ),
                  TextFormField(
                    //initialValue: price,
                    controller: postController,
                    decoration:
                        const InputDecoration(labelText: 'Posts Allowed'),
                    onSaved: (val) => posts = val,
                    validator: (val) => val!.isEmpty ? 'Posts Allowed' : null,
                  ),
                  TextFormField(
                    //initialValue: price,
                    controller: stickerController,
                    decoration:
                        const InputDecoration(labelText: 'Stickers Allowed'),
                    onSaved: (val) => stickers = val,
                    validator: (val) =>
                        val!.isEmpty ? 'Stickers Allowed' : null,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: addOrUpdatePlan,
                    child:
                        Text(editingDocId != null ? 'Update Plan' : 'Add Plan'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            /// ===== List =====
            Expanded(
              child: ListView.builder(
                itemCount: plans.length,
                itemBuilder: (context, index) {
                  final doc = plans[index];
                  final data = doc.data;
                  return Card(
                    child: ListTile(
                      title: Text(
                          '\$${data['price']}/${data['type']} -- ${data['chatbuffer']}/Chat Message -- ${data['callminutes']}/Minutes -- ${data['posts']}/Posts -- ${data['stickers']}/Stickers'),
                      subtitle: Text(data['description']),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => populateForm(doc),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deletePlan(doc.$id, data['id']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
