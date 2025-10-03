import 'dart:convert';
import 'dart:math';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:http/http.dart' as http;

Future<String?> generateToken(String roomName, String userName) async {
  try {
    if (userName.isEmpty) {
      userName = "User ${Random().nextInt(1000)} ";
    }
    final url = Uri.parse('http://138.199.218.203:8081/my-api.php');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'roomName': roomName,
        'participantName': userName,
      }),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['token'];
    } else {
      print('Error: ${response.statusCode}');
      print('Response: ${response.body}');
      return null;
    }
  } catch (e) {
    print('Exception: $e');
    return null;
  }
}
