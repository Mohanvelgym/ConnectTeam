import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesUtility {
  static const String tokenKey = "token";
  static const String userIdKey = "userId";
  static const String firstNameKey = "firstName";
  static const String lastNameKey = "lastName";
  static const String emailKey = "emailId";
  static const String mobileKey = "mobile";
  static const String userTypeKey = "userType";
  static const String statusKey = "status";

  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString(tokenKey, userData["token"] ?? "");
    await prefs.setInt(userIdKey, userData["userId"] ?? 0);
    await prefs.setString(firstNameKey, userData["firstName"] ?? "");
    await prefs.setString(lastNameKey, userData["lastName"] ?? "");
    await prefs.setString(emailKey, userData["emailId"] ?? "");
    await prefs.setString(mobileKey, userData["mobile"] ?? "");
    await prefs.setString(userTypeKey, userData["userType"] ?? "");
    await prefs.setString(statusKey, userData["status"] ?? "");
  }

  static Future<Map<String, dynamic>> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    return {
      "token": prefs.getString(tokenKey) ?? "",
      "userId": prefs.getInt(userIdKey) ?? 0,
      "firstName": prefs.getString(firstNameKey) ?? "",
      "lastName": prefs.getString(lastNameKey) ?? "",
      "emailId": prefs.getString(emailKey) ?? "",
      "mobile": prefs.getString(mobileKey) ?? "",
      "userType": prefs.getString(userTypeKey) ?? "",
      "status": prefs.getString(statusKey) ?? "",
    };
  }

  static Future<void> clearUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.remove(tokenKey);
    await prefs.remove(userIdKey);
    await prefs.remove(firstNameKey);
    await prefs.remove(lastNameKey);
    await prefs.remove(emailKey);
    await prefs.remove(mobileKey);
    await prefs.remove(userTypeKey);
    await prefs.remove(statusKey);
  }
}
