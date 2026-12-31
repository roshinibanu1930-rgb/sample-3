import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesStore extends ChangeNotifier {
  static const _defaultReminderKey = 'eventecho_default_reminder_days';
  static const _notificationsEnabledKey = 'eventecho_notifications_enabled';
  static const _displayNameKey = 'eventecho_display_name';
  static const _giftCategoryKey = 'eventecho_preferred_gift_category';
  static const _messageStyleKey = 'eventecho_preferred_message_style';

  int _defaultReminderDays = 3;
  bool _notificationsEnabled = true;
  String _displayName = 'EventEcho User';
  String _preferredGiftCategory = 'All';
  String _preferredMessageStyle = 'Warm';

  int get defaultReminderDays => _defaultReminderDays;
  bool get notificationsEnabled => _notificationsEnabled;
  String get displayName => _displayName;
  String get preferredGiftCategory => _preferredGiftCategory;
  String get preferredMessageStyle => _preferredMessageStyle;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _defaultReminderDays = prefs.getInt(_defaultReminderKey) ?? 3;
      _notificationsEnabled = prefs.getBool(_notificationsEnabledKey) ?? true;
      _displayName = prefs.getString(_displayNameKey) ?? 'EventEcho User';
      _preferredGiftCategory = prefs.getString(_giftCategoryKey) ?? 'All';
      _preferredMessageStyle = prefs.getString(_messageStyleKey) ?? 'Warm';
      notifyListeners();
    } catch (_) {
      // Keep defaults if local storage cannot be read.
    }
  }

  Future<bool> setPreferredGiftCategory(String category) async {
    final prev = _preferredGiftCategory;
    _preferredGiftCategory = category;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final ok = await prefs.setString(_giftCategoryKey, category);
      if (!ok) {
        _preferredGiftCategory = prev;
        notifyListeners();
      }
      return ok;
    } catch (_) {
      _preferredGiftCategory = prev;
      notifyListeners();
      return false;
    }
  }

  Future<bool> setPreferredMessageStyle(String style) async {
    final prev = _preferredMessageStyle;
    _preferredMessageStyle = style;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final ok = await prefs.setString(_messageStyleKey, style);
      if (!ok) {
        _preferredMessageStyle = prev;
        notifyListeners();
      }
      return ok;
    } catch (_) {
      _preferredMessageStyle = prev;
      notifyListeners();
      return false;
    }
  }

  Future<bool> setDefaultReminderDays(int days) async {
    final prev = _defaultReminderDays;
    _defaultReminderDays = days;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final ok = await prefs.setInt(_defaultReminderKey, days);
      if (!ok) {
        _defaultReminderDays = prev;
        notifyListeners();
      }
      return ok;
    } catch (_) {
      _defaultReminderDays = prev;
      notifyListeners();
      return false;
    }
  }

  Future<bool> setNotificationsEnabled(bool enabled) async {
    final prev = _notificationsEnabled;
    _notificationsEnabled = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final ok = await prefs.setBool(_notificationsEnabledKey, enabled);
      if (!ok) {
        _notificationsEnabled = prev;
        notifyListeners();
      }
      return ok;
    } catch (_) {
      _notificationsEnabled = prev;
      notifyListeners();
      return false;
    }
  }

  Future<bool> setDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    final prev = _displayName;
    _displayName = trimmed;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final ok = await prefs.setString(_displayNameKey, trimmed);
      if (!ok) {
        _displayName = prev;
        notifyListeners();
      }
      return ok;
    } catch (_) {
      _displayName = prev;
      notifyListeners();
      return false;
    }
  }
}
