import 'package:flutter/material.dart';
import 'package:real_estate_apps/features/auth/data/models/user_model.dart'
    as app;
import 'package:real_estate_apps/features/booking/presentation/screens/booking_success_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PropertyBookingScreen extends StatefulWidget {
  final String? propertyId;
  final String? userId;
  const PropertyBookingScreen({super.key, this.propertyId, this.userId});

  @override
  State<PropertyBookingScreen> createState() => _PropertyBookingScreenState();
}

class _PropertyBookingScreenState extends State<PropertyBookingScreen> {
  final _supabase = Supabase.instance.client;

  String selectedType = "In-Person";
  DateTime selectedDate = DateTime(2026, 3, 15);
  String selectedTime = "11:00 AM";
  app.User? currentUser;
  Map<String, dynamic>? property;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final supabaseUser = _supabase.auth.currentUser;
      if (supabaseUser != null) {
        final userRes = await _supabase
            .from('users')
            .select()
            .eq('id', supabaseUser.id)
            .maybeSingle();
        if (userRes != null) {
          currentUser = app.User.fromMap(Map<String, dynamic>.from(userRes));
        }
      }

      if (widget.propertyId != null) {
        final propRes = await _supabase
            .from('properties')
            .select('*, agents(*, users(full_name, avatar_url))')
            .eq('id', widget.propertyId!)
            .maybeSingle();
        if (propRes != null) {
          property = Map<String, dynamic>.from(propRes);
        }
      }
    } catch (e) {
      debugPrint('Booking fetch error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final title = property?['title'] ?? 'Modern Loft Downtown';
    final agentName = property?['agents']?['users']?['full_name'] ??
        property?['agents']?['agency_name'] ??
        'Sarah Johnson';
    final agentAvatar = property?['agents']?['users']?['avatar_url'] ?? '';
    final price = property?['price']?.toString() ?? '3,200';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Book a Tour",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                'https://images.unsplash.com/photo-1600585154340-be6161a56a0c',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                Text('\$$price/mo',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB))),
              ],
            ),
            const SizedBox(height: 16),
            Row(children: [
              CircleAvatar(
                radius: 22,
                backgroundImage:
                    agentAvatar.isNotEmpty ? NetworkImage(agentAvatar) : null,
                child: agentAvatar.isEmpty ? const Icon(Icons.person) : null,
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(agentName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                const Text('Verified Agent',
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
              ]),
            ]),
            const Divider(height: 32),
            const Text("Select Tour Type",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(children: [
              _typeButton("In-Person"),
              const SizedBox(width: 12),
              _typeButton("Video Call"),
            ]),
            const SizedBox(height: 24),
            const Text("Available Time Slots",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildTimeGrid(),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Booking Summary",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  _summaryRow("Property:", title),
                  _summaryRow("Date:", "March 15, 2026"),
                  _summaryRow("Time:", selectedTime),
                  _summaryRow("Type:", selectedType),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingSuccessScreen(
                      userId: currentUser?.id ?? widget.userId ?? '',
                      role: currentUser?.role ?? 'buyer',
                    ),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Confirm Booking",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _typeButton(String type) {
    bool isSelected = selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedType = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF2563EB) : Colors.grey[300]!,
            ),
          ),
          child: Center(
            child: Text(type,
                style: TextStyle(
                    color: isSelected ? const Color(0xFF2563EB) : Colors.black,
                    fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeGrid() {
    final times = [
      "9:00 AM",
      "10:00 AM",
      "11:00 AM",
      "1:00 PM",
      "2:00 PM",
      "3:00 PM"
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: times.length,
      itemBuilder: (context, index) {
        bool isSelected = selectedTime == times[index];
        return GestureDetector(
          onTap: () => setState(() => selectedTime = times[index]),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? const Color(0xFF2563EB) : Colors.grey[300]!,
              ),
            ),
            child: Center(
              child: Text(times[index],
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color:
                          isSelected ? const Color(0xFF2563EB) : Colors.black)),
            ),
          ),
        );
      },
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
