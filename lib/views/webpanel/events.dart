import 'dart:typed_data';

import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
import 'package:chat_app/services/appwrite/user_profile_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:intl/intl.dart';

class EventsCrudScreen extends StatefulWidget {
  const EventsCrudScreen({super.key});

  @override
  State<EventsCrudScreen> createState() => _EventsCrudScreenState();
}

class _EventsCrudScreenState extends State<EventsCrudScreen> {
  List<models.Document> events = [];
  List<models.Document> states = [];

  var selectedState;

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  String? editingDocId;

  Uint8List? _imageBytes;
  String? _fileName;

  @override
  void initState() {
    super.initState();
    fetchEvents();
    fetchStates();
  }

  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null) {
      setState(() {
        _imageBytes = result.files.first.bytes;
        _fileName = result.files.first.name;
      });
    }
  }

  Future<void> fetchEvents() async {
    try {
      final result = await AppwriteService().databases.listDocuments(
          databaseId: AppWriteConstant.DATABASEID,
          collectionId: AppWriteConstant.Events_COLLECTION_ID);
      setState(() {
        events = result.documents;
      });
    } catch (e) {
      print('Error fetching events: $e');
    }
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

  Future<void> createOrUpdateEvent() async {
    if (_formKey.currentState?.validate() != true ||
        selectedDate == null ||
        selectedTime == null) return;

    final data = {
      'title': titleController.text,
      'description': descController.text,
      'date': DateFormat('yyyy-MM-dd').format(selectedDate!),
      'time': selectedTime!.format(context),
    };

    try {
      if (_imageBytes != null) {
        final file = await AppwriteService().storage.createFile(
              bucketId: AppWriteConstant.BUCKET_ID,
              fileId: ID.unique(),
              file: InputFile.fromBytes(
                bytes: _imageBytes!,
                filename: _fileName!,
              ),
            );

        data['image'] = file.$id;
      }

      if (editingDocId == null) {
        // Create
        await AppwriteService().databases.createDocument(
              databaseId: AppWriteConstant.DATABASEID,
              collectionId: AppWriteConstant.Events_COLLECTION_ID,
              documentId: ID.unique(),
              data: data,
            );
      } else {
        // Update
        await AppwriteService().databases.updateDocument(
              databaseId: AppWriteConstant.DATABASEID,
              collectionId: AppWriteConstant.Events_COLLECTION_ID,
              documentId: editingDocId!,
              data: data,
            );
        editingDocId = null;
      }

      clearForm();
      fetchEvents();
    } catch (e) {
      print('Error saving event: $e');
    }
  }

  Future<void> deleteEvent(String docId) async {
    try {
      await AppwriteService().databases.deleteDocument(
            databaseId: AppWriteConstant.DATABASEID,
            collectionId: AppWriteConstant.Events_COLLECTION_ID,
            documentId: docId,
          );
      fetchEvents();
    } catch (e) {
      print('Error deleting event: $e');
    }
  }

  void loadEventForEdit(models.Document doc) {
    setState(() {
      editingDocId = doc.$id;
      titleController.text = doc.data['title'];
      descController.text = doc.data['description'];
      selectedDate = DateTime.parse(doc.data['date']);
      final timeParts = doc.data['time'].split(':');
      selectedTime = TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      );
    });
  }

  void clearForm() {
    setState(() {
      titleController.clear();
      descController.clear();
      selectedDate = null;
      selectedTime = null;
      editingDocId = null;
    });
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked != null) setState(() => selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Events Manager')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Form
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  TextFormField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  ElevatedButton(
                    onPressed: pickImage,
                    child: Text('Choose Picture'),
                  ),
                  if (_fileName != null) Text('Selected: $_fileName'),
                  SizedBox(
                    height: 16,
                  ),
                  Row(
                    children: [
                      Text("Select State"),
                      SizedBox(
                        width: 10,
                      ),
                      DropdownButton<String>(
                        value: selectedState,
                        items: states.map((plan) {
                          return DropdownMenuItem<String>(
                            value: plan.data['id'],
                            child: Text(plan.data['name']),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            selectedState = val;
                          });
                        },
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: pickDate,
                          child: Text(selectedDate == null
                              ? 'Select Date'
                              : DateFormat('yyyy-MM-dd').format(selectedDate!)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: pickTime,
                          child: Text(selectedTime == null
                              ? 'Select Time'
                              : selectedTime!.format(context)),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 16,
                  ),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: createOrUpdateEvent,
                        child:
                            Text(editingDocId == null ? 'Add Event' : 'Update'),
                      ),
                      const SizedBox(width: 10),
                      if (editingDocId != null)
                        TextButton(
                          onPressed: clearForm,
                          child: const Text('Cancel Edit'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Events Table
            Expanded(
              child: events.isEmpty
                  ? const Center(child: Text('No events found'))
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Image')),
                          DataColumn(label: Text('Title')),
                          DataColumn(label: Text('Description')),
                          DataColumn(label: Text('Date')),
                          DataColumn(label: Text('Time')),
                          DataColumn(label: Text('Actions')),
                        ],
                        rows: events.map((event) {
                          final data = event.data;
                          return DataRow(cells: [
                            (data['image'] == '' || data['image'] == 'none')
                                ? DataCell(Image.asset(
                                    "assets/pngs/user.png",
                                    width: 100,
                                  ))
                                : DataCell(
                                    Image.network(
                                      UserProfileService.getImageUrl(
                                          data['image']),
                                      width: 100,
                                    ),
                                  ),
                            DataCell(Text(data['title'] ?? '')),
                            DataCell(Text(data['description'] ?? '')),
                            DataCell(Text(data['date'] ?? '')),
                            DataCell(Text(data['time'] ?? '')),
                            DataCell(Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => loadEventForEdit(event),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () => deleteEvent(event.$id),
                                ),
                              ],
                            )),
                          ]);
                        }).toList(),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
