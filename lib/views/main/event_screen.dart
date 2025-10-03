import 'package:appwrite/models.dart' as models;
import 'package:chat_app/constants/app_colors.dart';
import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/services/appwrite/service_constant.dart';
// import 'package:chat_app/constants/events_data.dart';
import 'package:chat_app/views/widgets/event_card.dart';
import 'package:flutter/material.dart';

class EventScreen extends StatefulWidget {
  const EventScreen({super.key});

  @override
  State<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends State<EventScreen> {
  List<models.Document> events = [];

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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchEvents();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: (events.isEmpty)
            ? Center(child: CircularProgressIndicator())
            : Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                ),
                child: GridView.builder(
                  itemCount: events.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: screenWidth > 600 ? 3 : 2,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                    childAspectRatio: screenWidth / (screenHeight * 0.55),
                  ),
                  itemBuilder: (context, index) {
                    var data = {
                      'date': events[index].data['date'].toString(),
                      'month': '',
                      'title': events[index].data['title'].toString(),
                      'location': events[index].data['description'].toString(),
                      'time': events[index].data['time'].toString(),
                      'image': events[index].data['image'].toString(),
                    };
                    return EventCard(event: data);
                  },
                ),
              ),
      ),
    );
  }
}
