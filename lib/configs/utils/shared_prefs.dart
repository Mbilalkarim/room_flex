import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefs {
  static SharedPreferences? _instance;
  static bool _initialized = false;

  static SharedPreferences get instance {
    if (_instance == null || !_initialized) {
      throw Exception('SharedPrefs not initialized. Call init() first.');
    }
    return _instance!;
  }

  static Future<void> init() async {
    try {
      // Add retry logic for iOS 14 devices
      int retryCount = 0;
      const maxRetries = 3;

      while (retryCount < maxRetries) {
        try {
          _instance = await SharedPreferences.getInstance();
          _instance?.reload();
          // Test write/read to ensure it's working
          await _testPreferences();

          _initialized = true;
          print('SharedPreferences initialized successfully');
          return;
        } catch (e) {
          retryCount++;
          print('SharedPreferences init attempt $retryCount failed: $e');

          if (retryCount >= maxRetries) {
            rethrow;
          }

          // Wait before retry
          await Future.delayed(Duration(milliseconds: 100 * retryCount));
        }
      }
    } catch (e) {
      print('Failed to initialize SharedPreferences: $e');
      rethrow;
    }
  }

  // Test method to verify SharedPreferences is working
  static Future<void> _testPreferences() async {
    const testKey = 'test_init_key';
    const testValue = 'test_value';

    await _instance!.setString(testKey, testValue);
    final retrievedValue = _instance!.getString(testKey);

    if (retrievedValue != testValue) {
      throw Exception('SharedPreferences test failed');
    }

    // Clean up test key
    await _instance!.remove(testKey);
  }

  // Helper methods for common operations with error handling
  static Future<bool> setString(String key, String value) async {
    try {
      return await instance.setString(key, value);
    } catch (e) {
      print('Error setting string for key $key: $e');
      return false;
    }
  }

  static String? getString(String key, {String? defaultValue}) {
    try {
      return instance.getString(key) ?? defaultValue;
    } catch (e) {
      print('Error getting string for key $key: $e');
      return defaultValue;
    }
  }

  static Future<bool> setBool(String key, bool value) async {
    try {
      return await instance.setBool(key, value);
    } catch (e) {
      print('Error setting bool for key $key: $e');
      return false;
    }
  }

  static bool? getBool(String key, {bool? defaultValue}) {
    try {
      return instance.getBool(key) ?? defaultValue;
    } catch (e) {
      print('Error getting bool for key $key: $e');
      return defaultValue;
    }
  }

  static Future<bool> setInt(String key, int value) async {
    try {
      return await instance.setInt(key, value);
    } catch (e) {
      print('Error setting int for key $key: $e');
      return false;
    }
  }

  static int? getInt(String key, {int? defaultValue}) {
    try {
      return instance.getInt(key) ?? defaultValue;
    } catch (e) {
      print('Error getting int for key $key: $e');
      return defaultValue;
    }
  }

  static Future<bool> remove(String key) async {
    try {
      return await instance.remove(key);
    } catch (e) {
      print('Error removing key $key: $e');
      return false;
    }
  }

  static Future<bool> clear() async {
    try {
      return await instance.clear();
    } catch (e) {
      print('Error clearing SharedPreferences: $e');
      return false;
    }
  }
}
