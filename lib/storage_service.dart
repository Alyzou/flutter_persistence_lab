import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// A service class to handle all local storage operations using SharedPreferences.
/// This helps in separating the data persistence logic from the UI code.
class StorageService {

  // --- User Profile --- //

  /// Saves the user profile map as a JSON string in local storage.
  Future<void> saveUserProfile(Map<String, String> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userProfile', jsonEncode(profile)); // JSON is used to structure the data.
  }

  /// Retrieves the user profile from local storage, decoding it from a JSON string.
  Future<Map<String, String>?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileString = prefs.getString('userProfile');
    if (profileString != null) {
      Map<String, dynamic> decodedMap = jsonDecode(profileString);
      // Ensure all values in the map are cast to String.
      return decodedMap.map((key, value) => MapEntry(key, value.toString()));
    }
    return null;
  }

  // --- User Actions --- //

  /// Adds a new user action to the list of existing actions in local storage.
  Future<void> saveUserAction(String action) async {
    final prefs = await SharedPreferences.getInstance();
    // Retrieve the current list, or start a new one if it doesn't exist.
    List<String> actions = prefs.getStringList('userActions') ?? [];
    actions.add(action);
    await prefs.setStringList('userActions', actions);
  }

  /// Retrieves the list of all user actions from local storage.
  Future<List<String>> getUserActions() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('userActions') ?? [];
  }

  // --- Notifications --- //

  /// Adds a new notification string to the list in local storage.
  Future<void> saveNotification(String notification) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> notifications = prefs.getStringList('userNotifications') ?? [];
    notifications.add(notification);
    await prefs.setStringList('userNotifications', notifications);
  }

  /// Retrieves the list of all notifications from local storage.
  Future<List<String>> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('userNotifications') ?? [];
  }
}