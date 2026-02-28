import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BuildHeader extends StatefulWidget {
  final String name;
  final String? profileImageUrl;
  final VoidCallback? onTapAvatar;
  final VoidCallback? onProfileUpdated;

  const BuildHeader({
    super.key,
    required this.name,
    this.profileImageUrl,
    this.onTapAvatar,
    this.onProfileUpdated,
  });

  @override
  State<BuildHeader> createState() => _BuildHeaderState();
}

class _BuildHeaderState extends State<BuildHeader> {
  String? _resolvedName;
  String? _resolvedAvatarUrl;
  bool _isLoading = false;
  var _role = 'Agent';
  @override
  void initState() {
    super.initState();
    _resolveUserData();
  }

  Future<void> _resolveUserData() async {
    final uuidPattern = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        caseSensitive: false);
    if (uuidPattern.hasMatch(widget.name)) {
      setState(() => _isLoading = true);
      try {
        final res = await Supabase.instance.client
            .from('users')
            .select('full_name, avatar_url, role')
            .eq('id', widget.name)
            .maybeSingle();
        if (res != null && mounted) {
          setState(() {
            _resolvedName = res['full_name'] ?? 'Agent';
            _resolvedAvatarUrl = res['avatar_url'];
            _isLoading = false;
            _role = res['role'].toString();
          });
        }
      } catch (_) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _resolvedName ?? widget.name;
    final avatarUrl = _resolvedAvatarUrl ?? widget.profileImageUrl;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B4E8F), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 16,
        right: 16,
        bottom: 24,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onTapAvatar,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  backgroundImage: (avatarUrl != null && avatarUrl.isNotEmpty)
                      ? NetworkImage(avatarUrl)
                      : null,
                  child: (avatarUrl == null || avatarUrl.isEmpty)
                      ? const Icon(Icons.person, size: 40, color: Colors.grey)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt,
                        size: 12, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _isLoading
                ? const LinearProgressIndicator(color: Colors.white70)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Welcome back,',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 14)),
                      Text(
                        displayName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      ),
                      Text('$_role Dashboard',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 12)),
                    ],
                  ),
          ),
          IconButton(
            onPressed: widget.onProfileUpdated,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
