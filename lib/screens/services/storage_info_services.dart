import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/contact_model.dart';

class LocalStorageService {
  static const String _contactsKey = 'contacts';

  Future<void> saveContact(Map<String, dynamic> contactData) async {
    final prefs = await SharedPreferences.getInstance();
    final contacts = await getContacts();
    contacts.add(contactData);
    await prefs.setString(_contactsKey, json.encode(contacts));
  }

  Future<List<Map<String, dynamic>>> getContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = prefs.getString(_contactsKey);
    if (contactsJson != null) {
      final List<dynamic> contactsList = json.decode(contactsJson);
      return contactsList.cast<Map<String, dynamic>>();
    }
    return [];
  }

  Future<void> clearContacts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_contactsKey);
  }
}


class ComexService {
  final String baseUrl = "https://petroinfotech.com/Digihrv2Webapi/api/DeviceMgt";

  Future<List<Interest>> fetchComexMasterDDL() async {
    final response = await http.get(Uri.parse("$baseUrl/GetComexMasterDDL"));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => Interest.fromJson(item)).toList();
    } else {
      throw Exception("Failed to load dropdown data");
    }
  }


  Future<bool> saveComexVisitor(ComexVisitor visitor) async {
    final url = Uri.parse("$baseUrl/SaveComexVisitor");

    final body                        = {
      "name": visitor.visitorName,
      "company": visitor.companyName,
      "designation": visitor.designation,
      "email": visitor.email,
      "phone": visitor.phoneNumber,
      "comexMasterId": visitor.comexMasterId,
      "comments": visitor.comments,
      "comexId": visitor.comexId,
      "areaofint": visitor.areaofint,
      "address": visitor.addressofAttendee,
    };

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "accept": "*/*",
      },
      body: json.encode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print("Save failed: ${response.statusCode} -> ${response.body}");
      return false;
    }
  }

  Future<List<ComexVisitor>> fetchVisitors() async {
    final url = Uri.parse("$baseUrl/GetComexVisitor");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => ComexVisitor.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load visitors");
    }
  }

}
