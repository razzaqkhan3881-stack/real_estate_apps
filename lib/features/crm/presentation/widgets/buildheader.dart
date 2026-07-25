import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:real_estate_apps/core/providers/user_profile_provider.dart';

class BuildHeader extends StatelessWidget {
  final String userId;
  final String? fallbackName;
  final String? fallbackAvatarUrl;
  final VoidCallback? onTapAvatar;

  const BuildHeader({
    super.key,
    required this.userId,
    this.fallbackName,
    this.fallbackAvatarUrl,
    this.onTapAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProfileProvider>();

    final displayName = provider.fullName ?? fallbackName ?? 'Agent';
    final avatarUrl = provider.avatarUrl ?? fallbackAvatarUrl;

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
            onTap: onTapAvatar,
            child: Stack(
              children: [
                CircleAvatar(
                  key: ValueKey(avatarUrl),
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
            child: provider.isLoading
                ? const LinearProgressIndicator(color: Colors.white70)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome back,',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      Text(
                        displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${provider.role} Dashboard',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12),
                      ),
                    ],
                  ),
          ),
          IconButton(
            onPressed: () => context.read<UserProfileProvider>().refresh(),
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
