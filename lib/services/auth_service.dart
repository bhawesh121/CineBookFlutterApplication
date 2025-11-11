import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _usersKey = 'app_users';
  static const String _currentUserKey = 'current_user';
  static const String _isLoggedInKey = 'is_logged_in';

  /// Check if user is logged in
  Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  /// Get current logged in user
  Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_currentUserKey);

    if (userString == null) return null;

    return jsonDecode(userString) as Map<String, dynamic>;
  }

  /// Sign up new user
  Future<bool> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Get existing users
      final users = await _getAllUsers();

      // Check if email already exists
      if (users.any((user) => user['email'] == email)) {
        return false;
      }

      // Create new user
      final newUser = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': name,
        'email': email,
        'phone': phone,
        'password': password, // In production, hash this!
        'createdAt': DateTime.now().toIso8601String(),
      };

      // Add to users list
      users.add(newUser);

      // Save users
      await prefs.setString(_usersKey, jsonEncode(users));

      // Set as current user
      await prefs.setString(_currentUserKey, jsonEncode(newUser));
      await prefs.setBool(_isLoggedInKey, true);

      return true;
    } catch (e) {
      print('Sign up error: $e');
      return false;
    }
  }

  /// Login user
  Future<bool> login(String email, String password) async {
    try {
      final users = await _getAllUsers();

      // Find user with matching email and password
      final user = users.firstWhere(
        (user) => user['email'] == email && user['password'] == password,
        orElse: () => {},
      );

      if (user.isEmpty) {
        return false;
      }

      // Set as current user
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, jsonEncode(user));
      await prefs.setBool(_isLoggedInKey, true);

      return true;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    await prefs.setBool(_isLoggedInKey, false);
  }

  /// Get all users (private method)
  Future<List<Map<String, dynamic>>> _getAllUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersString = prefs.getString(_usersKey);

      if (usersString == null || usersString.isEmpty) {
        return [];
      }

      final List<dynamic> usersList = jsonDecode(usersString);
      return usersList.map((user) => user as Map<String, dynamic>).toList();
    } catch (e) {
      print('Get users error: $e');
      return [];
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    required String name,
    required String phone,
  }) async {
    try {
      final currentUser = await getCurrentUser();
      if (currentUser == null) return false;

      // Update user data
      currentUser['name'] = name;
      currentUser['phone'] = phone;

      // Update in users list
      final users = await _getAllUsers();
      final index = users.indexWhere((u) => u['id'] == currentUser['id']);

      if (index != -1) {
        users[index] = currentUser;

        // Save updated users
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_usersKey, jsonEncode(users));
        await prefs.setString(_currentUserKey, jsonEncode(currentUser));

        return true;
      }

      return false;
    } catch (e) {
      print('Update profile error: $e');
      return false;
    }
  }

  /// Delete account
  Future<bool> deleteAccount() async {
    try {
      final currentUser = await getCurrentUser();
      if (currentUser == null) return false;

      // Remove from users list
      final users = await _getAllUsers();
      users.removeWhere((u) => u['id'] == currentUser['id']);

      // Save updated users
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_usersKey, jsonEncode(users));

      // Logout
      await logout();

      return true;
    } catch (e) {
      print('Delete account error: $e');
      return false;
    }
  }
}