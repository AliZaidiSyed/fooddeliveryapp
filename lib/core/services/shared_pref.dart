import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedpreferenceHelper {
  static String userIdKey = "USERKEY";
  static String userNameKey = "USERNAMEKEY";
  static String userEmailKey = "USEREMAILKEY";
  static String userImageKey = "USERIMAGEKEY";
  static String userAddressKey = "USERADRESSKEY";

  static const sessionUidKey = 'SESSION_UID';

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(sessionUidKey);
    for (final key in [userIdKey, userNameKey, userEmailKey, userImageKey, userAddressKey]) {
      await prefs.remove(key);
    }
  }

  static Future<String?> getLegacyAddress(String id, String email) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(userIdKey) != id || prefs.getString(userEmailKey)?.trim().toLowerCase() != email.trim().toLowerCase()) return null;
    final address = prefs.getString(userAddressKey)?.trim();
    return address == null || address.isEmpty ? null : address;
  }

  static Future<void> saveSession(String uid, String id, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(sessionUidKey);
    await prefs.setString(userIdKey, id);
    await prefs.setString(userNameKey, data['Name']?.toString() ?? '');
    await prefs.setString(userEmailKey, data['Email']?.toString() ?? '');
    for (final entry in {userImageKey: data['ProfileImageUrl'], userAddressKey: data['Address']}.entries) {
      if (entry.value == null || entry.value.toString().isEmpty) {
        await prefs.remove(entry.key);
      } else {
        await prefs.setString(entry.key, entry.value.toString());
      }
    }
    if (FirebaseAuth.instance.currentUser?.uid != uid) throw StateError('Session changed');
    await prefs.setString(sessionUidKey, uid);
  }

  static Future<String?> _getSessionValue(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || prefs.getString(sessionUidKey) != uid) return null;
    return prefs.getString(key);
  }

  static Future<bool> saveUserId(String getUserId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.setString(userIdKey, getUserId);
  }

  static Future<bool> saveUserName(String getUserName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.setString(userNameKey, getUserName);
  }

  static Future<bool> saveUserEmail(String getUserEmail) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.setString(userEmailKey, getUserEmail);
  }

  static Future<bool> saveUserImage(String getUserImage) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.setString(userImageKey, getUserImage);
  }

  static Future<bool> saveUserAddress(String getUserAddress) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.setString(userAddressKey, getUserAddress);
  }

  static Future<String?> getUserId() async {
    return _getSessionValue(userIdKey);
  }

  static Future<String?> getUserName() async {
    return _getSessionValue(userNameKey);
  }

  static Future<String?> getUserEmail() async {
    return _getSessionValue(userEmailKey);
  }

  static Future<String?> getUserImage() async {
    return _getSessionValue(userImageKey);
  }

  static Future<String?> getUserAddress() async {
    return _getSessionValue(userAddressKey);
  }
}
