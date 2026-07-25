import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:real_estate_apps/core/providers/user_profile_provider.dart';
import 'package:real_estate_apps/features/auth/data/models/user_model.dart';
import 'package:real_estate_apps/features/auth/presentation/screens/login_screen.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/buildheader.dart';
import 'package:real_estate_apps/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:real_estate_apps/core/widgets/info_tile.dart';
import 'package:real_estate_apps/core/widgets/switch_tile.dart';
import 'package:real_estate_apps/core/widgets/action_tile.dart';
import 'package:real_estate_apps/core/widgets/logout_tile.dart';
import 'package:real_estate_apps/core/widgets/section_title.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;
  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _supabase = Supabase.instance.client;

  User? currentUser;
  bool isLoading = true;
  bool _isUploading = false;
  bool _isSavingPreference = false;

  bool _pushNotifications = true;
  bool _emailUpdates = true;
  bool _locationServices = false;

  @override
  void initState() {
    super.initState();
    _fetchCurrentUser();
  }

  Future<void> _fetchCurrentUser() async {
    try {
      final res = await _supabase
          .from('users')
          .select()
          .eq('id', widget.userId)
          .maybeSingle();

      if (res != null && mounted) {
        final data = Map<String, dynamic>.from(res);
        setState(() {
          currentUser = User.fromMap(data);
          isLoading = false;
          _pushNotifications = data['push_notifications'] as bool? ?? true;
          _emailUpdates = data['email_updates'] as bool? ?? true;
          _locationServices = data['location_services'] as bool? ?? false;
        });

        if (mounted) {
          context.read<UserProfileProvider>().fetchUser(widget.userId);
        }
      }
    } catch (e) {
      debugPrint('Error fetching user: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _updatePreference(String column, bool newValue, bool oldValue,
      void Function(bool) setter) async {
    setState(() {
      setter(newValue);
      _isSavingPreference = true;
    });

    try {
      await _supabase
          .from('users')
          .update({column: newValue}).eq('id', currentUser!.id);

      if (mounted) {
        setState(() => _isSavingPreference = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_preferenceMessage(column, newValue)),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          setter(oldValue);
          _isSavingPreference = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update preference: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _preferenceMessage(String column, bool value) {
    switch (column) {
      case 'push_notifications':
        return value
            ? 'Push notifications enabled'
            : 'Push notifications disabled';
      case 'email_updates':
        return value ? 'Email updates enabled' : 'Email updates disabled';
      case 'location_services':
        return value
            ? 'Location services enabled'
            : 'Location services disabled';
      default:
        return 'Preference updated';
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    if (currentUser == null) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (picked == null) return;

    setState(() => _isUploading = true);

    try {
      final bytes = await picked.readAsBytes();

      if (bytes.lengthInBytes > 5 * 1024 * 1024) {
        throw Exception('Image must be less than 5MB');
      }

      const fixedExt = 'jpg';
      final supabaseFileName = 'avatars/${currentUser!.id}.$fixedExt';

      await _supabase.storage.from('avatars').uploadBinary(
            supabaseFileName,
            bytes,
            fileOptions:
                const FileOptions(contentType: 'image/jpeg', upsert: true),
          );

      final baseUrl =
          _supabase.storage.from('avatars').getPublicUrl(supabaseFileName);

      final freshUrl = '$baseUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      await _supabase
          .from('users')
          .update({'avatar_url': baseUrl}).eq('id', currentUser!.id);

      if (!kIsWeb) {
        final docDir = await getApplicationDocumentsDirectory();
        final uploadsDir = Directory('${docDir.path}/uploads');
        if (!await uploadsDir.exists()) {
          await uploadsDir.create(recursive: true);
        }
        final localFile =
            File(p.join(uploadsDir.path, '${currentUser!.id}.$fixedExt'));
        await localFile.writeAsBytes(bytes);
        debugPrint('Saved local copy: ${localFile.path}');
      }

      if (mounted) {
        setState(() {
          currentUser = currentUser!.copyWith(avatarUrl: freshUrl);
        });

        context.read<UserProfileProvider>().updateAvatarUrl(freshUrl);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile photo updated!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Avatar upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Upload failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _changePassword() async {
    final ctrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm Password',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D68FF)),
            onPressed: () async {
              if (ctrl.text != confirmCtrl.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Passwords do not match')),
                );
                return;
              }
              if (ctrl.text.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Password must be 6+ characters')),
                );
                return;
              }
              Navigator.pop(ctx);
              try {
                await _supabase.auth
                    .updateUser(UserAttributes(password: ctrl.text));
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password changed successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            child: const Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
            'This will permanently delete your account and all data. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _supabase.from('users').delete().eq('id', widget.userId);
      await _supabase.auth.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _logout() async {
    await _supabase.auth.signOut();
    if (!mounted) return;
    context.read<UserProfileProvider>().clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _goToEditProfile() async {
    if (currentUser == null) return;
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditProfileScreen(user: currentUser!)),
    );
    if (result == true) {
      await _fetchCurrentUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text('User not found')));
    }

    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                BuildHeader(
                  userId: widget.userId,
                  fallbackName: currentUser!.fullName,
                  fallbackAvatarUrl: currentUser!.avatarUrl.isNotEmpty
                      ? currentUser!.avatarUrl
                      : null,
                  onTapAvatar: _pickAndUploadAvatar,
                ),
                if (_isUploading)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black38,
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: Colors.white),
                            SizedBox(height: 10),
                            Text('Uploading...',
                                style: TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const SectionTitle(title: 'Account Information'),
            InfoTile(
              icon: Icons.person_outline,
              title: 'Full Name',
              subtitle: currentUser!.fullName,
              onEdit: _goToEditProfile,
            ),
            InfoTile(
              icon: Icons.email_outlined,
              title: 'Email',
              subtitle: currentUser!.email,
              onEdit: _goToEditProfile,
            ),
            InfoTile(
              icon: Icons.phone_outlined,
              title: 'Phone',
              subtitle: currentUser!.phone,
              onEdit: _goToEditProfile,
            ),
            InfoTile(
              icon: Icons.badge_outlined,
              title: 'Role',
              subtitle: currentUser!.role,
              onEdit: _goToEditProfile,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  const Text(
                    'Preferences',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                  if (_isSavingPreference) ...[
                    const SizedBox(width: 10),
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SwitchTile(
              icon: Icons.notifications_outlined,
              title: 'Push Notifications',
              value: _pushNotifications,
              onChanged: (v) => _updatePreference(
                'push_notifications',
                v,
                _pushNotifications,
                (val) => _pushNotifications = val,
              ),
            ),
            SwitchTile(
              icon: Icons.mail_outline,
              title: 'Email Updates',
              value: _emailUpdates,
              onChanged: (v) => _updatePreference(
                'email_updates',
                v,
                _emailUpdates,
                (val) => _emailUpdates = val,
              ),
            ),
            SwitchTile(
              icon: Icons.location_on_outlined,
              title: 'Location Services',
              value: _locationServices,
              onChanged: (v) => _updatePreference(
                'location_services',
                v,
                _locationServices,
                (val) => _locationServices = val,
              ),
            ),
            const SizedBox(height: 16),
            const SectionTitle(title: 'Account Actions'),
            ActionTile(
              icon: Icons.lock_outline,
              title: 'Change Password',
              onTap: _changePassword,
            ),
            ActionTile(
              icon: Icons.help_outline,
              title: 'Help & Support',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening support...')),
              ),
            ),
            ActionTile(
              icon: Icons.delete_outline,
              title: 'Delete Account',
              color: Colors.red,
              onTap: _deleteAccount,
            ),
            LogoutTile(onTap: _logout),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
