import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VirtualTourScreen extends StatefulWidget {
  final String propertyId;
  final String propertyTitle;

  const VirtualTourScreen({
    super.key,
    required this.propertyId,
    required this.propertyTitle,
  });

  @override
  State<VirtualTourScreen> createState() => _VirtualTourScreenState();
}

class _VirtualTourScreenState extends State<VirtualTourScreen> {
  final _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _images = [];
  bool _loading = true;
  int _currentIndex = 0;
  bool _isPlaying = false;

  final List<String> _roomLabels = [
    'Living Room',
    'Kitchen',
    'Bedroom',
    'Bathroom',
    'Exterior',
    'Dining Room',
    'Garage',
    'Balcony',
  ];

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async {
    try {
      final res = await _supabase
          .from('property_images')
          .select()
          .eq('property_id', widget.propertyId)
          .order('is_primary', ascending: false);

      if (mounted) {
        setState(() {
          _images = (res as List?)
                  ?.map((e) => Map<String, dynamic>.from(e as Map))
                  .toList() ??
              [];
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _getRoomLabel(int index) {
    if (index < _roomLabels.length) return _roomLabels[index];
    return 'Room ${index + 1}';
  }

  void _goToRoom(int index) {
    if (index < 0 || index >= _images.length) return;
    setState(() {
      _currentIndex = index;
      _isPlaying = false;
    });
  }

  void _next() => _goToRoom(_currentIndex + 1);
  void _prev() => _goToRoom(_currentIndex - 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121826),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.propertyTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          _circleAction(Icons.videocam_outlined),
          _circleAction(Icons.image_outlined),
          const SizedBox(width: 16),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _images.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    Expanded(child: _buildTourView()),
                    _buildBottomControls(),
                  ],
                ),
    );
  }

  Widget _buildTourView() {
    final currentImage = _images[_currentIndex];
    final imgUrl = currentImage['image_url'] as String? ?? '';
    final roomLabel = _getRoomLabel(_currentIndex);

    return Stack(
      children: [
        GestureDetector(
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity == null) return;
            if (details.primaryVelocity! < 0) {
              _next();
            } else {
              _prev();
            }
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.grey[900],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: imgUrl.isNotEmpty
                  ? Image.network(
                      imgUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (_, __, ___) => _imageFallback(),
                    )
                  : _imageFallback(),
            ),
          ),
        ),
        Positioned(
          top: 20,
          left: 32,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF009688),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.videocam, color: Colors.white, size: 16),
                SizedBox(width: 4),
                Text(
                  'AR Mode',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 20,
          right: 32,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_currentIndex + 1} / ${_images.length}',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
        if (_currentIndex > 0)
          Positioned(
            left: 24,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                onTap: _prev,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chevron_left,
                      color: Colors.white, size: 28),
                ),
              ),
            ),
          ),
        if (_currentIndex < _images.length - 1)
          Positioned(
            right: 24,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                onTap: _next,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chevron_right,
                      color: Colors.white, size: 28),
                ),
              ),
            ),
          ),
        Center(
          child: GestureDetector(
            onTap: () => setState(() => _isPlaying = !_isPlaying),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                color: _isPlaying ? Colors.blue.withOpacity(0.8) : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: _isPlaying ? Colors.white : Colors.blue,
                size: 40,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          left: 32,
          right: 32,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      roomLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Room ${_currentIndex + 1} of ${_images.length}',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_images.length, (index) {
                      return GestureDetector(
                        onTap: () => _goToRoom(index),
                        child: _roomChip(
                          _getRoomLabel(index),
                          index == _currentIndex,
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _bottomAction(Icons.fullscreen, 'Fullscreen', () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Fullscreen mode')),
            );
          }),
          _bottomAction(Icons.share_outlined, 'Share', () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Share link copied!')),
            );
          }),
          _bottomAction(Icons.download_outlined, 'Save', () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Image saved!')),
            );
          }),
        ],
      ),
    );
  }

  Widget _circleAction(IconData icon) {
    return Container(
      margin: const EdgeInsets.only(left: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _roomChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? Colors.white.withOpacity(0.2)
            : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: isSelected ? Border.all(color: Colors.white30) : null,
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
    );
  }

  Widget _bottomAction(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_not_supported, color: Colors.white54, size: 60),
            SizedBox(height: 12),
            Text('Image unavailable', style: TextStyle(color: Colors.white54)),
          ],
        ),
      );

  Widget _buildEmptyState() => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_off, color: Colors.white38, size: 70),
            SizedBox(height: 16),
            Text(
              'No tour images available',
              style: TextStyle(color: Colors.white54, fontSize: 16),
            ),
          ],
        ),
      );
}
