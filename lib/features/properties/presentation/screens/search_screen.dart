import 'package:flutter/material.dart';
import 'package:real_estate_apps/features/properties/presentation/screens/searchresult_screen.dart';

class AdvancedFiltersScreen extends StatefulWidget {
  final String initialQuery;

  const AdvancedFiltersScreen({
    super.key,
    this.initialQuery = '',
  });

  @override
  State<AdvancedFiltersScreen> createState() => _AdvancedFiltersScreenState();
}

class _AdvancedFiltersScreenState extends State<AdvancedFiltersScreen> {
  late final TextEditingController _searchController;

  String selectedType = 'Apartment';
  String selectedBedrooms = '1+';
  String selectedBathrooms = '2+';
  String selectedVibe = 'Urban';
  String selectedCommute = 'Under 30 min';

  Map<String, bool> amenities = {
    'Parking': true,
    'Pet Friendly': true,
    'Gym': false,
    'Pool': false,
    'Balcony': false,
  };

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchResultScreen(
          query: _searchController.text.trim(),
          type: selectedType,
          bedrooms: selectedBedrooms,
          bathrooms: selectedBathrooms,
          vibe: selectedVibe,
          commute: selectedCommute,
          amenities: amenities,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Advanced Filters",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              onSubmitted: (_) => _applyFilters(),
              decoration: InputDecoration(
                hintText: 'Search location, property...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (_, value, __) => value.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => _searchController.clear(),
                        )
                      : const SizedBox.shrink(),
                ),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildLabel("Property Type"),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              childAspectRatio: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              physics: const NeverScrollableScrollPhysics(),
              children: ['Apartment', 'House', 'Villa', 'Studio']
                  .map((type) => _buildSelectableButton(
                        type,
                        selectedType,
                        (v) => setState(() => selectedType = v),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 25),
            _buildLabel("Bedrooms"),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Any', '1+', '2+', '3+', '4+']
                    .map((num) => Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: _buildSelectableButton(
                            num,
                            selectedBedrooms,
                            (v) => setState(() => selectedBedrooms = v),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 25),
            _buildLabel("Bathrooms"),
            Row(
              children: ['Any', '1+', '2+', '3+']
                  .map((num) => Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: _buildSelectableButton(
                          num,
                          selectedBathrooms,
                          (v) => setState(() => selectedBathrooms = v),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 25),
            _buildLabel("Amenities"),
            ...amenities.keys.map((key) => CheckboxListTile(
                  title: Text(key,
                      style:
                          TextStyle(color: Colors.blueGrey[700], fontSize: 15)),
                  value: amenities[key],
                  activeColor: Colors.teal,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (v) => setState(() => amenities[key] = v!),
                )),
            const SizedBox(height: 25),
            _buildLabel("Neighborhood Vibe"),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              childAspectRatio: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              physics: const NeverScrollableScrollPhysics(),
              children: ['Urban', 'Suburban', 'Quiet', 'Family']
                  .map((vibe) => _buildSelectableButton(
                        vibe,
                        selectedVibe,
                        (v) => setState(() => selectedVibe = v),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 25),
            _buildLabel("Commute Time"),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCommute,
                  isExpanded: true,
                  items: ['Under 15 min', 'Under 30 min', 'Under 45 min']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedCommute = v!),
                ),
              ),
            ),
            const SizedBox(height: 35),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        selectedType = 'Apartment';
                        selectedBedrooms = '1+';
                        selectedBathrooms = '2+';
                        selectedVibe = 'Urban';
                        selectedCommute = 'Under 30 min';
                        amenities.updateAll((_, __) => false);
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: BorderSide(color: Colors.grey[300]!),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Reset",
                        style: TextStyle(color: Colors.black)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      "Apply Filters",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 5),
      child: Text(
        text,
        style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey[800]),
      ),
    );
  }

  Widget _buildSelectableButton(
      String label, String currentVal, Function(String) onTap) {
    final isSelected = label == currentVal;
    return GestureDetector(
      onTap: () => onTap(label),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[50]?.withOpacity(0.4) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey[200]!,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.blue[700] : Colors.blueGrey[600],
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
