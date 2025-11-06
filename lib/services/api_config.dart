import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:ems/models/dailyReport_model.dart';
import 'package:ems/models/user_model.dart';
import 'package:ems/utils/sharedpreferences.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../common/Snackbar.dart/common_Snackbar.dart';

//  http://103.174.10.244/ems/
// const String baseUrl = "http://103.174.10.244:8080/employee-management-api";
const String baseUrl = "http://103.174.10.244:8080/ems-api"; //Live
// const String baseUrl = "http://localhost:8080";
// String baseUrl = 'http://192.168.1.100:8080'; // Example IP
// final String baseUrl = 'http://10.0.2.2:8080';
// final String baseUrl = 'http://192.168.0.47:8080';

const String loginEndpoint = "/auth/login";
const String signUpEndpoint = "/auth/signup";
const String allUsersEndpoint = "/auth/all-user";
const String deleteEndpoint = "/auth/";
const String dailyReportEndpoint = "/work-reports/";
const String announcementEndpoint = "/announcements";
const String addAnnouncementEndpoint = "/announcements/add";
const String dailyReportupdateEndpoint = "/work-reports/update/";
const String deleteReportupdateEndpoint = "/work-reports/delete/";
const String beverageEndpoint = "/beverages/all";
const String beveragevotesEndpoint = "/beverages/view-votes";
const String votingbeverageEndpoint = "/beverages/vote";
const String addNewReportEndpoint = "/work-reports/create";
const String workreportallEndpoint = "/work-reports/all-employees";
const String userworkreportallEndpoint = "/work-reports/";
const String deleteAnnouncementEndpoint = "/announcements/delete/";
const String sendFeedbackEndpoint = "/feedbacks/send-email";

class Result<T> {
  final T? data;
  final String? error;

  Result({this.data, this.error});

  bool get hasError => error != null && error!.isNotEmpty;
}

class ApiService {
  static final http.Client _client = http.Client();

  static Future<Map<String, String>> _getHeaders(
      {bool includeAuth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      "Accept": "application/json"
    };

    if (includeAuth) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString("token");
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = "Bearer $token";
      }
    }
    return headers;
  }

  static Future<Map<String, dynamic>?> loginUser(
      String email, String password) async {
    try {
      final String url = '$baseUrl$loginEndpoint';
      final headers = await _getHeaders();
      final body = json.encode({'emailId': email, 'password': password});

      print("🟢 Login API: $url");
      print("🟢 Headers: $headers");
      print("🟢 Request Body: $body");

      final response = await _client
          .post(
            Uri.parse(url),
            headers: headers,
            body: body,
          )
          .timeout(const Duration(seconds: 10));

      print("🟢 Response Status: ${response.statusCode}");
      print("🟢 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data == null || data.isEmpty) {
          throw Exception("Empty response data");
        }

        await SharedPreferencesUtility.saveUserData(data);
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);

        return data;
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        final String errorMessage = errorData["message"] ?? "Login failed.";
        throw Exception(errorMessage);
      }
    } on SocketException catch (_) {
      throw Exception("No internet connection. Please check your network.");
    } on TimeoutException catch (_) {
      throw Exception("Request timed out. Please try again.");
    } on FormatException catch (_) {
      throw Exception("Invalid server response. Please contact support.");
    } catch (e) {
      throw Exception("Unexpected error: $e");
    }
  }

  static Future<Map<String, dynamic>?> addUser({
    required String firstName,
    required String lastName,
    required String emailId,
    required String employeeId,
    required String mobile,
    required String password,
    required String userType,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl$signUpEndpoint'),
        headers: await _getHeaders(),
        body: json.encode({
          'firstName': firstName,
          'lastName': lastName,
          'emailId': emailId,
          'employeeId': employeeId,
          'mobile': mobile,
          'password': password,
          'userType': userType,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        return {'error': 'Failed to add user'};
      }
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  static Future<List<User>> fetchAllUsers() async {
    try {
      final headers = await _getHeaders();
      final response = await _client.get(
        Uri.parse('$baseUrl$allUsersEndpoint'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        print("🔴 Fetch Users Failed: Status Code ${response.statusCode}");
        return []; // ✅ Return empty list instead of null
      }
    } catch (e) {
      print("🔴 Exception Occurred: $e");
      return []; // ✅ Ensure the function always returns a valid List<User>
    }
  }

  static Result<T> _handleResponse<T>(
      http.Response response, T Function(dynamic) parseData) {
    try {
      switch (response.statusCode) {
        case 200:
          // print("response.body :${response.body}");
          return Result(data: parseData(jsonDecode(response.body)));
        case 201:
          return Result(data: parseData(jsonDecode(response.body)));
        case 204:
          return Result(data: parseData(response.body)); // No content
        case 400:
          return Result(error: "Bad Request: Invalid data provided.");
        case 401:
          return Result(error: " Something went wrong");
        case 403:
          return Result(
              error: "Forbidden: You don't have permission.",
              data: parseData(response.body));
        case 404:
          return Result(error: "Try again: Requested resource does not exist.");
        default:
          return Result(
              error: "Error ${response.statusCode}: ${response.body}");
      }
    } on SocketException {
      return Result(error: "Network error: Check your connection.");
    } on FormatException {
      return Result(error: "Format error: Invalid JSON response.");
    } catch (e) {
      return Result(error: "Unexpected error: $e");
    }
  }

  static Future<bool> deleteUser(int userId) async {
    final String url = "$baseUrl$deleteEndpoint$userId";

    try {
      final response = await _client.delete(
        Uri.parse(url),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print("✅ User deleted successfully");
        return true;
      } else {
        print(
            "❌ Failed to delete user: ${response.statusCode} - ${response.body}");
        return false;
      }
    } catch (e) {
      print("❌ Error deleting user: $e");
      return false;
    }
  }

  // Beverages
  static Future<Result<List<Map<String, dynamic>>>> fetchBeverages() async {
    final Uri url = Uri.parse("$baseUrl$beverageEndpoint");

    try {
      final response = await _client.get(
        url,
        headers: await _getHeaders(includeAuth: true),
      );

      return _handleResponse<List<Map<String, dynamic>>>(
        response,
        (data) => data is List ? List<Map<String, dynamic>>.from(data) : [],
      );
    } catch (e) {
      return Result(error: "Unexpected error: $e");
    }
  }

  //Beverage Votes
  static Future<Result<List<Map<String, dynamic>>>> fetchVotes() async {
    final Uri url = Uri.parse("$baseUrl$beveragevotesEndpoint");

    try {
      // print("Fetching votes from: $url");

      final headers = await _getHeaders(includeAuth: true);
      // print("Headers: $headers");

      final response = await _client.get(url, headers: headers);

      // print("Response Status Code: ${response.statusCode}");
      // print("Response Body: ${response.body}");

      return _handleResponse<List<Map<String, dynamic>>>(
        response,
        (data) => data is List ? List<Map<String, dynamic>>.from(data) : [],
      );
    } catch (e) {
      print("Error fetching votes: $e");
      return Result(error: "Unexpected error: $e");
    }
  }

//Daily work report fetch
  static Future<Result<List<DailyReport>>> dailyWorkReport(
      String userId) async {
    final Uri url = Uri.parse("$baseUrl$dailyReportEndpoint$userId");

    try {
      final response = await _client.get(
        url,
        headers: await _getHeaders(includeAuth: true),
      );
      return _handleResponse<List<DailyReport>>(
        response,
        (data) => data is List
            ? data.map((item) => DailyReport.fromJson(item)).toList()
            : [],
      );
    } catch (e) {
      return Result(error: "Unexpected error: $e");
    }
  }

//Delete Work report
  static Future<Result<String>> deleteWorkReport(int reportId) async {
    final Uri url = Uri.parse("$baseUrl$deleteReportupdateEndpoint$reportId");

    try {
      final response = await _client.delete(
        url,
        headers: await _getHeaders(includeAuth: true),
      );

      return _handleResponse<String>(
        response,
        (data) => data,
      );
    } catch (e) {
      return Result(error: "Unexpected error: $e");
    }
  }

//Update the daily Report
  static Future<Result<bool>> updateDailyReport(
      int reportId, Map<String, dynamic> updatedData) async {
    final Uri url = Uri.parse("$baseUrl$dailyReportupdateEndpoint$reportId");

    try {
      final response = await _client.put(
        url,
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode(updatedData),
      );

      return _handleResponse<bool>(
        response,
        (data) => true,
      );
    } catch (e) {
      return Result(error: "Unexpected error: $e");
    }
  }

//Insert new Report
  static Future<Result<bool>> addDailyReport(
      Map<String, dynamic> updatedData) async {
    final Uri url = Uri.parse("$baseUrl$addNewReportEndpoint");

    try {
      final response = await _client.post(
        url,
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode(updatedData),
      );

      return _handleResponse<bool>(
        response,
        (data) => true,
      );
    } catch (e) {
      return Result(error: "Unexpected  New user error: $e");
    }
  }

  //voting for Beverages
  static Future<Result<String>> voteBeverage(
      Map<String, dynamic> updatedData) async {
    final Uri url = Uri.parse("$baseUrl$votingbeverageEndpoint");

    try {
      final response = await _client.post(
        url,
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode(updatedData),
      );

      return _handleResponse<String>(
        response,
        (data) => response.body ?? "Server error",
      );
    } catch (e) {
      return Result(error: "Unexpected  New user error: $e");
    }
  }

  //Work report all
  static Future<Result<List<Map<String, dynamic>>>> workReportall() async {
    final Uri url = Uri.parse("$baseUrl$workreportallEndpoint");

    try {
      final response = await _client.get(
        url,
        headers: await _getHeaders(includeAuth: true),
      );

      // print("API Call: $url");
      // print("Status Code: ${response.statusCode}");
      // print("Response Body: ${response.body}");

      return _handleResponse<List<Map<String, dynamic>>>(
        response,
        (data) {
          if (data is List) {
            // print("Final Parsed Data: $data");
            return List<Map<String, dynamic>>.from(data);
          }
          return [];
        },
      );
    } catch (e) {
      return Result(error: "Unexpected error: $e");
    }
  }

  //User Wise work report
  static Future<Result<List<Map<String, dynamic>>>> userWiseworkReportall(
      String userId) async {
    final Uri url = Uri.parse("$baseUrl$userworkreportallEndpoint$userId");

    try {
      final response = await _client.get(
        url,
        headers: await _getHeaders(includeAuth: true),
      );

      // print("API Call: $url");
      // print("Status Code: ${response.statusCode}");
      // print("Response Body: ${response.body}");

      return _handleResponse<List<Map<String, dynamic>>>(
        response,
        (data) {
          if (data is List) {
            return List<Map<String, dynamic>>.from(data);
          }
          return [];
        },
      );
    } catch (e) {
      return Result(error: "Unexpected error: $e");
    }
  }

  static Future<bool> deleteAnnouncements(int announceId) async {
    final String url = "$baseUrl$deleteAnnouncementEndpoint$announceId";

    try {
      final response = await _client.delete(
        Uri.parse(url),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ User deleted successfully");
        return true;
      } else {
        print(
            "❌ Failed to delete user: ${response.statusCode} - ${response.body}");
        return false;
      }
    } catch (e) {
      print("❌ Error deleting user: $e");
      return false;
    }
  }

  static Future<List<dynamic>?> fetchAnnouncements() async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl$announcementEndpoint'),
        headers: await _getHeaders(includeAuth: true),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        ToastHelper.showToast(
            "Failed to load announcements. Status Code: ${response.statusCode}",
            isSuccess: false);
        return null;
      }
    } catch (e) {
      if (e is SocketException) {
        ToastHelper.showToast(
            "Connection timed out. Please check your internet connection.",
            isSuccess: false);
      } else {
        ToastHelper.showToast("Unexpected error occurred: $e",
            isSuccess: false);
      }
      return null;
    }
  }

  static Future<bool> postAnnouncement(Map payload, {bool date = false}) async {
    // if (message.isEmpty || subject.isEmpty) {
    //   ToastHelper.showToast("Type something in the field", isSuccess: false);
    //   return false;
    // }

    try {
      // if (date) {
      //   var payload={
      //     "subject": subject,
      //     "message": message,
      //     "fromDate": '',
      //     "toDate": ''
      //   };
      // }else{
      //   var payload={
      //     "subject": subject,
      //     "message": message,
      //   };
      // }
      // var shared = await SharedPreferencesUtility.getUserData();
      final response = await _client.post(
        Uri.parse('$baseUrl$addAnnouncementEndpoint'),
        headers: await _getHeaders(includeAuth: true),
        body: json.encode(payload),
      );
      print("Announce response :::::::  ${response.body}");

      if (response.statusCode == 201) {
        return true;
      } else {
        ToastHelper.showToast("Failed to post announcement", isSuccess: false);
        return false;
      }
    } catch (e) {
      ToastHelper.showToast("Unexpected error occurred: $e", isSuccess: false);
      return false;
    }
  }

  //Feed sent
  static Future<bool> postFeedback(Map<String, dynamic> payroll) async {
    if (payroll.isEmpty) {
      ToastHelper.showToast("Type something in the field", isSuccess: false);
      return false;
    }

    try {
      final String url = '$baseUrl$sendFeedbackEndpoint';
      final headers = await _getHeaders(includeAuth: true);
      final String requestBody = json.encode(payroll);

      final response = await _client.post(
        Uri.parse(url),
        headers: headers,
        body: requestBody,
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      ToastHelper.showToast("Unexpected error occurred: $e", isSuccess: false);
      return false;
    }
  }

  static Future<bool> forgotPassword(String email) async {
    final String url = "$baseUrl/auth/forgot_password";

    try {
      final headers = await _getHeaders();
      final requestBody = json.encode({'emailId': email});

      final response = await _client.post(
        Uri.parse(url),
        headers: headers,
        body: requestBody,
      );

      if (response.statusCode == 200) {
        print("✅ OTP sent successfully.");
        return true;
      } else {
        try {
          final Map<String, dynamic> errorData = json.decode(response.body);
          final String errorMessage =
              errorData["message"] ?? "Failed to send OTP.";
          print("❌ Error: $errorMessage");
        } catch (jsonError) {
          print("❌ JSON Parsing Error: ${response.body}");
        }
        return false;
      }
    } catch (e) {
      print("❌ Exception in forgotPassword: $e");
      return false;
    }
  }

  // Verify OTP
  static Future<Map<String, dynamic>> verifyOtp(String email, int otp) async {
    final url = Uri.parse("$baseUrl/auth/verify_otp");
    try {
      final response = await _client.post(
        url,
        headers: await _getHeaders(),
        body: jsonEncode({"emailId": email, "otp": otp}),
      );

// body: jsonEncode({"emailId": email, "otp": otp}),
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return data;
      } else {
        throw data["message"] ?? "Invalid OTP";
      }
    } catch (e) {
      throw "Error: $e";
    }
  }

// Reset Password
  static Future<Map<String, dynamic>?> resetPassword(
      String token, String password) async {
    final url = Uri.parse("$baseUrl/auth/reset_password");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"token": token, "password": password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("Error: ${response.statusCode} - ${response.body}");
        return null;
      }
    } catch (e) {
      print("Exception: $e");
      return null;
    }
  }
}
