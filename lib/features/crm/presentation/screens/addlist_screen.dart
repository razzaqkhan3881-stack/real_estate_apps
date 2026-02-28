import 'dart:io';
import 'dart:typed_data';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:real_estate_apps/core/widgets/my_elevatedbutton.dart';
import 'package:real_estate_apps/core/widgets/my_textinputfield.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/buildamenitiesgrid.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/buildpicturebox.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class AddListScreen extends StatefulWidget {
  const AddListScreen({super.key});

  @override
  State<AddListScreen> createState() => _AddListScreenState();
}

class _AddListScreenState extends State<AddListScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final areaController = TextEditingController();
  final streetController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipController = TextEditingController();
  final bedroomsController = TextEditingController();
  final bathroomsController = TextEditingController();

  final List<String> items = [
    'Apartment',
    'House',
    'Condo',
    'Townhouse',
    'Villa'
  ];
  String? selectedValue;
  late RealtimeChannel _notificationsChannel; 
  List<String> selectedAmenities = [];
  List<XFile> selectedImages = [];
  bool _isSaving = false;

  final ImagePicker _picker = ImagePicker();
  @override
  void initState() {
    super.initState();
    final user = supabase.auth.currentUser;
    if (user != null) {
      // _subscribeToNotifications(user.id);
    }
  }

//  void _subscribeToNotifications(String currentUserId) {
//   _notificationsChannel = supabase.channel('notifications_channel');

//   _notificationsChannel.on(
//     RealtimeListenTypes.postgresChanges,
//     ChannelFilter(
//       event: 'INSERT',
//       schema: 'public',
//       table: 'notifications',
//       filter: 'user_id=eq.$currentUserId',
//     ),
//     (payload, [_]) {
//       final newNotification = payload['new'];
//       if (mounted && newNotification != null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(newNotification['title'] ?? 'New notification'),
//           ),
//         );
//       }
//     },
//   );

//   _notificationsChannel.subscribe();
// }
  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    areaController.dispose();
    streetController.dispose();
    cityController.dispose();
    stateController.dispose();
    zipController.dispose();
    bedroomsController.dispose();
    bathroomsController.dispose();
    super.dispose();
  }

  Future<void> pickImages() async {
    final images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() => selectedImages.addAll(images));
    }
  }

  Future<void> saveLocally(XFile image) async {
    try {
      final directory = await getApplicationDocumentsDirectory();

      final uploadDir = Directory('${directory.path}/uploads');

      if (!await uploadDir.exists()) {
        await uploadDir.create(recursive: true);
      }

      final file = File('${uploadDir.path}/${image.name}');
      final bytes = await image.readAsBytes();

      await file.writeAsBytes(bytes);

      debugPrint("Saved locally at: ${file.path}");
    } catch (e) {
      debugPrint("Local save error: $e");
    }
  }

  Future<String?> uploadImage(XFile image, String propertyId) async {
    const bucket = 'avatars'; 
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${image.name.toLowerCase()}';
    final path = '$propertyId/$fileName'; 

    try {
      if (kIsWeb) {
        await supabase.storage.from(bucket).uploadBinary(
              path,
              await image.readAsBytes(),
              fileOptions: const FileOptions(upsert: true),
            );
      } else {
        await supabase.storage.from(bucket).upload(path, File(image.path));
      }

      final publicUrl =
          supabase.storage.from(bucket).getPublicUrl(path).toString();
      debugPrint('Uploaded image URL: $publicUrl');
      return publicUrl;
    } catch (e) {
      debugPrint('Upload error: $e');
      return null;
    }
  }

  Future<void> saveProperty() async {
    if (titleController.text.isEmpty ||
        selectedValue == null ||
        priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);

    try {
      final agentRes = await supabase
          .from('agents')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();
      if (agentRes == null) throw 'Agent not found';
      final agentId = agentRes['id'] as String;

      final propertyRes = await supabase
          .from('properties')
          .insert({
            'agent_id': agentId,
            'title': titleController.text.trim(),
            'description': descriptionController.text.trim(),
            'property_type': selectedValue,
            'purpose': 'rent', 
            'price': double.parse(priceController.text),
            'area_sqft': int.tryParse(areaController.text),
            'bedrooms': int.tryParse(bedroomsController.text),
            'bathrooms': int.tryParse(bathroomsController.text),
            'city': cityController.text.trim(),
            'location': streetController.text.trim(),
            'parking': selectedAmenities.contains('Parking'),
            'pet_friendly': selectedAmenities.contains('Pet Friendly'),
            'wifi': selectedAmenities.contains('Wi-Fi'),
            'heating': selectedAmenities.contains('Heating'),
            'ac': selectedAmenities.contains('Air Conditioning'),
            'pool': selectedAmenities.contains('Pool'),
            'is_active': true,
          })
          .select()
          .maybeSingle();

      if (propertyRes == null) throw 'Failed to insert property';
      final propertyId = propertyRes['id'] as String;

      for (int i = 0; i < selectedImages.length; i++) {
        final url = await uploadImage(selectedImages[i], propertyId);
        if (url != null) {
          await supabase.from('property_images').insert({
            'property_id': propertyId,
            'image_url': url,
            'is_primary': i == 0,
          });
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Property published successfully!')),
      );
      Navigator.pop(context);

      final agents =
          await supabase.from('users').select('id').eq('role', 'agent');
      for (var agent in agents) {
        await notifyUser(
          agent['id'],
          'New Property Added',
          'A new property "${titleController.text}" has been listed.',
          'property',
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> notifyUser(
      String userId, String title, String body, String type) async {
    await supabase.from('notifications').insert({
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Add New Listing',
            style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Property Photos',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: pickImages,
                      child: const PictureBox(
                        child: Icon(Icons.add_a_photo, color: Colors.blue),
                      ),
                    ),
                    ...selectedImages.map(
                      (img) => Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: PictureBox(
                          child: kIsWeb
                              ? FutureBuilder<Uint8List>(
                                  future: img.readAsBytes(),
                                  builder: (_, snap) => snap.hasData
                                      ? Image.memory(snap.data!,
                                          fit: BoxFit.cover)
                                      : const CircularProgressIndicator(),
                                )
                              : Image.file(File(img.path), fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              MyTextInputField(
                label: "Property Title *",
                controller: titleController,
                hint: "e.g. Modern Loft Downtown",
              ),
              const SizedBox(height: 16),
              const Text('Property Type *',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonHideUnderline(
                child: DropdownButton2<String>(
                  isExpanded: true,
                  hint: const Text('Select Type'),
                  items: items
                      .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                      .toList(),
                  value: selectedValue,
                  onChanged: (v) => setState(() => selectedValue = v),
                  buttonStyleData: ButtonStyleData(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.black38),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: MyTextInputField(
                      label: "Bedrooms",
                      controller: bedroomsController,
                      hint: "e.g. 2",
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MyTextInputField(
                      label: "Bathrooms",
                      controller: bathroomsController,
                      hint: "e.g. 1",
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              MyTextInputField(
                label: "Square Footage",
                controller: areaController,
                hint: "e.g. 1200",
                keyboardType: TextInputType.number,
              ),
              MyTextInputField(
                label: "Price (Monthly Rent) *",
                controller: priceController,
                hint: "e.g. 1500",
                keyboardType: TextInputType.number,
              ),
              MyTextInputField(
                label: "Street Address",
                controller: streetController,
                hint: "e.g. 1234 Main Street",
              ),
              Row(
                children: [
                  Expanded(
                    child: MyTextInputField(
                        label: "City",
                        controller: cityController,
                        hint: "e.g. New York"),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MyTextInputField(
                        label: "State",
                        controller: stateController,
                        hint: "e.g. NY"),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MyTextInputField(
                      label: "Zip",
                      controller: zipController,
                      hint: "12345",
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              MyTextInputField(
                label: "Description",
                controller: descriptionController,
                hint: "Describe the property...",
                keyboardType: TextInputType.multiline,
                padding: const EdgeInsets.only(bottom: 20),
              ),
              const SizedBox(height: 8),
              const Text('Amenities',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              BuildAmenitiesGrid(
                amenities: const [
                  "Wi-Fi",
                  "Air Conditioning",
                  "Heating",
                  "Washer/Dryer",
                  "Parking",
                  "Gym",
                  "Pool",
                  "Pet Friendly"
                ],
                onSelectionChanged: (selected) =>
                    setState(() => selectedAmenities = selected),
              ),
              const SizedBox(height: 32),
              MyElevatedButton(
                text: _isSaving ? "Publishing..." : "Publish Listing",
                onTap: _isSaving ? null : saveProperty,
                backgroundColor: const Color(0xFF2563EB),
                textColor: Colors.white,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
