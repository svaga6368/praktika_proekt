import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student_data.dart';
import '../models/medical_data.dart';
import '../models/test_data.dart';
import '../models/user.dart';

class ApiService {
  final String baseUrl = "";

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<List<ScheduleItem>> getSchedule(int groupId) async {
    final token = await _getToken();
    final response = await http.get(Uri.parse('$baseUrl/schedule/$groupId'), headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) return (jsonDecode(response.body) as List).map((e) => ScheduleItem.fromJson(e)).toList();
    return [];
  }

  Future<List<MoodLog>> getMoodLogs() async {
    final token = await _getToken();
    final response = await http.get(Uri.parse('$baseUrl/mood'), headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) return (jsonDecode(response.body) as List).map((e) => MoodLog.fromJson(e)).toList();
    return [];
  }

  Future<void> logMood(int level, String note) async {
    final token = await _getToken();
    await http.post(Uri.parse('$baseUrl/mood'), headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'}, body: jsonEncode({'level': level, 'note': note}));
  }

  Future<List<MedicalDocument>> getMedicalDocuments() async {
    final token = await _getToken();
    final response = await http.get(Uri.parse('$baseUrl/medical'), headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) return (jsonDecode(response.body) as List).map((e) => MedicalDocument.fromJson(e)).toList();
    return [];
  }

  Future<void> submitMedicalDocument(Map<String, dynamic> doc) async {
    final token = await _getToken();
    await http.post(Uri.parse('$baseUrl/medical'), headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'}, body: jsonEncode(doc));
  }

  Future<void> updateMedicalDocument(int id, String status) async {
    final token = await _getToken();
    await http.put(Uri.parse('$baseUrl/medical/$id'), headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'}, body: jsonEncode({'status': status}));
  }

  Future<List<Test>> getTests() async {
    final token = await _getToken();
    final response = await http.get(Uri.parse('$baseUrl/tests'), headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) return (jsonDecode(response.body) as List).map((e) => Test.fromJson(e)).toList();
    return [];
  }

  Future<void> submitTestResult(Map<String, dynamic> result) async {
    final token = await _getToken();
    await http.post(Uri.parse('$baseUrl/tests/submit'), headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'}, body: jsonEncode(result));
  }

  Future<void> createTest(Map<String, dynamic> test) async {
    final token = await _getToken();
    await http.post(Uri.parse('$baseUrl/tests'), headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'}, body: jsonEncode(test));
  }

  Future<Map<String, dynamic>?> getTeacherAnalytics() async {
    final token = await _getToken();
    final response = await http.get(Uri.parse('$baseUrl/teacher/analytics'), headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) return jsonDecode(response.body);
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final token = await _getToken();
    final response = await http.get(Uri.parse('$baseUrl/users'), headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) return (jsonDecode(response.body) as List).map((e) => User.fromJson(e)).toList();
    return [];
  }

  Future<void> changeUserRole(int userId, String role) async {
    final token = await _getToken();
    await http.put(Uri.parse('$baseUrl/users/$userId/role?role=$role'), headers: {'Authorization': 'Bearer $token'});
  }
}
