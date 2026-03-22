import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isInitialized = false;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isInitialized => _isInitialized;

  AuthProvider() {
    print('[AuthProvider] Initializing...');
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      print('[AuthProvider] Starting _loadUser...');
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('current_user');
      if (userJson != null) {
        _currentUser = User.fromJson(json.decode(userJson));
        print('[AuthProvider] User loaded: ${_currentUser!.email}');
      } else {
        print('[AuthProvider] No user found in storage.');
      }
    } catch (e) {
      print('[AuthProvider] Error loading user: $e');
    } finally {
      _isInitialized = true;
      print('[AuthProvider] _isInitialized set to true, notifying listeners.');
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      print('[AuthProvider] Attempting login for email: $email');
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString('users') ?? '{}';
      final Map<String, dynamic> usersMap = json.decode(usersJson);

      if (usersMap.containsKey(email)) {
        final user = User.fromJson(usersMap[email]);
        if (user.password == password) {
          _currentUser = user;
          await prefs.setString('current_user', json.encode(user.toJson()));
          print('[AuthProvider] Login successful for: $email');
          notifyListeners();
          return true;
        } else {
          print('[AuthProvider] Password mismatch for: $email');
        }
      } else {
        print('[AuthProvider] User not found: $email');
      }
    } catch (e) {
      print('[AuthProvider] Error during login: $e');
    }
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      print('[AuthProvider] Attempting register for email: $email');
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString('users') ?? '{}';
      final Map<String, dynamic> usersMap = json.decode(usersJson);

      if (usersMap.containsKey(email)) {
        print('[AuthProvider] Registration failed: Email already exists ($email)');
        return false;
      }

      final newUser = User(
        id: DateTime.now().toString(),
        email: email,
        name: name,
        password: password,
      );

      usersMap[email] = newUser.toJson();
      await prefs.setString('users', json.encode(usersMap));

      _currentUser = newUser;
      await prefs.setString('current_user', json.encode(newUser.toJson()));
      print('[AuthProvider] Registration successful, auto-logged in: $email');
      notifyListeners();
      return true;
    } catch (e) {
      print('[AuthProvider] Error during registration: $e');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      print('[AuthProvider] Attempting logout for user: ${_currentUser?.email}');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('current_user');
      _currentUser = null;
      print('[AuthProvider] Logout successful.');
      notifyListeners();
    } catch (e) {
      print('[AuthProvider] Error during logout: $e');
    }
  }
}
