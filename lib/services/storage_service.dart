import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A simple storage service that works on web and mobile
class StorageService {
  static SharedPreferences? _prefs;
  static final Map<String, String> _memoryStorage = {};

  static Future<void> init() async {
    if (!kIsWeb) {
      try {
        _prefs = await SharedPreferences.getInstance();
      } catch (e) {
        debugPrint('StorageService init error: $e');
      }
    }
  }

  static Future<bool> setString(String key, String value) async {
    try {
      if (kIsWeb) {
        // Use browser localStorage for web
        _memoryStorage[key] = value;
        // Try to use SharedPreferences if available
        try {
          if (_prefs == null) {
            _prefs = await SharedPreferences.getInstance();
          }
          return await _prefs!.setString(key, value);
        } catch (e) {
          // Fallback to memory storage
          _memoryStorage[key] = value;
          return true;
        }
      } else {
        if (_prefs == null) {
          _prefs = await SharedPreferences.getInstance();
        }
        return await _prefs!.setString(key, value);
      }
    } catch (e) {
      debugPrint('StorageService setString error: $e');
      // Fallback to memory storage
      _memoryStorage[key] = value;
      return true;
    }
  }

  static Future<String?> getString(String key) async {
    try {
      if (kIsWeb) {
        // Try SharedPreferences first
        try {
          if (_prefs == null) {
            _prefs = await SharedPreferences.getInstance();
          }
          final value = _prefs!.getString(key);
          if (value != null) return value;
        } catch (e) {
          // Fallback to memory storage
        }
        return _memoryStorage[key];
      } else {
        if (_prefs == null) {
          _prefs = await SharedPreferences.getInstance();
        }
        return _prefs!.getString(key);
      }
    } catch (e) {
      debugPrint('StorageService getString error: $e');
      return _memoryStorage[key];
    }
  }

  static Future<bool> setBool(String key, bool value) async {
    try {
      if (kIsWeb) {
        _memoryStorage[key] = value.toString();
        // Try to use SharedPreferences if available
        try {
          if (_prefs == null) {
            _prefs = await SharedPreferences.getInstance();
          }
          return await _prefs!.setBool(key, value);
        } catch (e) {
          _memoryStorage[key] = value.toString();
          return true;
        }
      } else {
        if (_prefs == null) {
          _prefs = await SharedPreferences.getInstance();
        }
        return await _prefs!.setBool(key, value);
      }
    } catch (e) {
      debugPrint('StorageService setBool error: $e');
      _memoryStorage[key] = value.toString();
      return true;
    }
  }

  static Future<bool?> getBool(String key) async {
    try {
      if (kIsWeb) {
        // Try SharedPreferences first
        try {
          if (_prefs == null) {
            _prefs = await SharedPreferences.getInstance();
          }
          final value = _prefs!.getBool(key);
          if (value != null) return value;
        } catch (e) {
          // Fallback to memory storage
        }
        final value = _memoryStorage[key];
        if (value == null) return null;
        return value == 'true';
      } else {
        if (_prefs == null) {
          _prefs = await SharedPreferences.getInstance();
        }
        return _prefs!.getBool(key);
      }
    } catch (e) {
      debugPrint('StorageService getBool error: $e');
      final value = _memoryStorage[key];
      if (value == null) return null;
      return value == 'true';
    }
  }

  static Future<bool> remove(String key) async {
    try {
      if (kIsWeb) {
        _memoryStorage.remove(key);
        // Try to use SharedPreferences if available
        try {
          if (_prefs == null) {
            _prefs = await SharedPreferences.getInstance();
          }
          return await _prefs!.remove(key);
        } catch (e) {
          return true;
        }
      } else {
        if (_prefs == null) {
          _prefs = await SharedPreferences.getInstance();
        }
        return await _prefs!.remove(key);
      }
    } catch (e) {
      debugPrint('StorageService remove error: $e');
      _memoryStorage.remove(key);
      return true;
    }
  }
}

