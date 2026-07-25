import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProfileProvider extends ChangeNotifier {
  String? _fullName;
  String? _avatarUrl;
  String _role = 'Agent';
  bool _isLoading = false;
  String? _currentUserId;

  bool _avatarManuallySet = false;

  String? get fullName => _fullName;
  String? get avatarUrl => _avatarUrl;
  String get role => _role;
  bool get isLoading => _isLoading;

  static final _uuidPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  Future<void> fetchUser(String userId) async {
    if (!_uuidPattern.hasMatch(userId)) return;
    _currentUserId = userId;

    _isLoading = true;
    notifyListeners();

    try {
      final res = await Supabase.instance.client
          .from('users')
          .select('full_name, avatar_url, role')
          .eq('id', userId)
          .maybeSingle();

      if (res != null) {
        _fullName = res['full_name'] ?? 'Agent';
        _role = res['role']?.toString() ?? 'Agent';

        if (!_avatarManuallySet) {
          _avatarUrl = res['avatar_url'];
        }
      }
    } catch (_) {
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateAvatarUrl(String freshUrl) {
    _avatarUrl = freshUrl;
    _avatarManuallySet = true;
    notifyListeners();
  }

  void refresh() {
    _avatarManuallySet = false;
    if (_currentUserId != null) fetchUser(_currentUserId!);
  }

  void clear() {
    _fullName = null;
    _avatarUrl = null;
    _role = 'Agent';
    _isLoading = false;
    _currentUserId = null;
    _avatarManuallySet = false;
    notifyListeners();
  }
}
