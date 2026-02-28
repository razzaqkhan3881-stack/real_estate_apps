import 'package:flutter/material.dart';

class NeighborhoodInsightsScreen extends StatelessWidget {
  const NeighborhoodInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Neighborhood Insights",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(color: Colors.grey[200], height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Hyper-Local Data",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            _buildScoreCard(
              "Walkability Score",
              "92/100",
              0.92,
              const Color(0xFF0D9488),
            ),
            _buildScoreCard(
              "Transit Score",
              "88/100",
              0.88,
              const Color(0xFF2563EB),
            ),
            _buildStatusCard(
              "Air Quality Index",
              "Good",
              "AQI: 42 (Low pollution)",
              const Color(0xFFDCFCE7),
              const Color(0xFF166534),
            ),
            _buildStatusCard(
              "Noise Level",
              "Moderate",
              "55-65 dB (Urban average)",
              const Color(0xFFFEF9C3),
              const Color(0xFF854D0E),
            ),
            const SizedBox(height: 32),
            const Text(
              "Nearby Amenities",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            _buildAmenityItem(
              Icons.shopping_cart_outlined,
              "Whole Foods Market",
              "0.3 miles • 5 min walk",
              const Color(0xFFDBEAFE),
              Colors.blue,
            ),
            _buildAmenityItem(
              Icons.calendar_today_outlined,
              "Mission Dolores Park",
              "0.5 miles • 10 min walk",
              const Color(0xFFD1FAE5),
              Colors.green,
            ),
            _buildAmenityItem(
              Icons.train_outlined,
              "24th St Mission BART",
              "0.2 miles • 4 min walk",
              const Color(0xFFF3E8FF),
              Colors.purple,
            ),
            _buildAmenityItem(
              Icons.menu_book_outlined,
              "Mission High School",
              "0.7 miles • Rating: 8/10",
              const Color(0xFFFEE2E2),
              Colors.red,
            ),
            const SizedBox(height: 32),
            const Text(
              "Commute Times",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            _buildCommuteRow(Icons.business_outlined, "Downtown SF", "12 min"),
            _buildCommuteRow(
              Icons.apartment_outlined,
              "Silicon Valley",
              "45 min",
            ),
            _buildCommuteRow(
              Icons.airplanemode_active_outlined,
              "SFO Airport",
              "28 min",
            ),
            const SizedBox(height: 32),
            const Text(
              "Safety & Crime Stats",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            _buildSafetyCard(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCard(
    String title,
    String score,
    double progress,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(
                score,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withOpacity(0.1),
              color: color,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
    String title,
    String status,
    String subtitle,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: textColor.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Text(
            status,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: textColor,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenityItem(
    IconData icon,
    String title,
    String subtitle,
    Color iconBg,
    Color iconColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommuteRow(IconData icon, String destination, String time) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueGrey, size: 20),
          const SizedBox(width: 12),
          Text(
            destination,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          Text(
            time,
            style: const TextStyle(
              color: Color(0xFF2563EB),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCFCE7)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Safety Rating",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              Text(
                "7.5/10",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Color(0xFF15803D),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            "Above city average. Low violent crime rate.",
            style: TextStyle(color: Colors.black54, fontSize: 14),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: Color(0xFF166534),
                size: 16,
              ),
              SizedBox(width: 6),
              Text(
                "Data from SF Police Dept (2026)",
                style: TextStyle(
                  color: Color(0xFF166534),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
