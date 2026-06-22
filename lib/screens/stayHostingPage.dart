import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StayHostingPage extends StatefulWidget {
  const StayHostingPage({super.key});

  @override
  State<StayHostingPage> createState() => _StayHostingPageState();
}

class _StayHostingPageState extends State<StayHostingPage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);
  final Color orange = const Color(0xFFD97706);

  final SupabaseClient supabase = Supabase.instance.client;

  bool communityLoading = true;
  bool staysLoading = true;

  String userCommunity = 'General User';

  List<Map<String, dynamic>> stays = [];
  Map<String, Map<String, dynamic>> hostProfiles = {};

  @override
  void initState() {
    super.initState();
    loadUserCommunity();
    fetchApprovedStays();
  }

  bool get canHostStay {
    return userCommunity == 'Chakma' ||
        userCommunity == 'Marma' ||
        userCommunity == 'Garo';
  }

  String safeText(dynamic value, String fallback) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return fallback;
    return text;
  }

  String formatPrice(dynamic price) {
    if (price == null) return '0';

    final priceText = price.toString();

    if (priceText.endsWith('.00')) {
      return priceText.replaceAll('.00', '');
    }

    return priceText;
  }

  Future<void> loadUserCommunity() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        if (!mounted) return;

        setState(() {
          userCommunity = 'General User';
          communityLoading = false;
        });
        return;
      }

      final data = await supabase
          .from('profiles')
          .select('community')
          .eq('id', user.id)
          .single();

      if (!mounted) return;

      setState(() {
        userCommunity = data['community']?.toString() ?? 'General User';
        communityLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        userCommunity = 'General User';
        communityLoading = false;
      });
    }
  }

  Future<void> fetchApprovedStays() async {
    try {
      setState(() {
        staysLoading = true;
      });

      final data = await supabase
          .from('stays')
          .select(
            'id, host_id, title, community, location, price_per_night, guest_capacity, contact_phone, description, image_url, image_path, status, created_at',
          )
          .eq('status', 'approved')
          .order('created_at', ascending: false);

      final stayList = List<Map<String, dynamic>>.from(data);

      final hostIds = stayList
          .map((item) => item['host_id']?.toString())
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toSet()
          .toList();

      final Map<String, Map<String, dynamic>> profileMap = {};

      if (hostIds.isNotEmpty) {
        final profileData = await supabase
            .from('profiles')
            .select('id, name, email, phone, community')
            .inFilter('id', hostIds);

        for (final profile in List<Map<String, dynamic>>.from(profileData)) {
          profileMap[profile['id'].toString()] = profile;
        }
      }

      if (!mounted) return;

      setState(() {
        stays = stayList;
        hostProfiles = profileMap;
        staysLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        staysLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load stays: $e'),
        ),
      );
    }
  }

  String hostName(Map<String, dynamic> stay) {
    final hostId = stay['host_id']?.toString();

    if (hostId == null) {
      return 'Unknown Host';
    }

    return hostProfiles[hostId]?['name']?.toString() ?? 'Unknown Host';
  }

  String hostPhone(Map<String, dynamic> stay) {
    final hostId = stay['host_id']?.toString();

    if (hostId == null) {
      return stay['contact_phone']?.toString() ?? 'No phone found';
    }

    return hostProfiles[hostId]?['phone']?.toString() ??
        stay['contact_phone']?.toString() ??
        'No phone found';
  }

  String hostEmail(Map<String, dynamic> stay) {
    final hostId = stay['host_id']?.toString();

    if (hostId == null) {
      return 'No email found';
    }

    return hostProfiles[hostId]?['email']?.toString() ?? 'No email found';
  }

  Widget headerSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 34, 26, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4EA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: darkGreen,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Community Stay',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: darkGreen,
                fontSize: 27,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget introCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8EC),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFFFE0B8)),
        ),
        child: Row(
          children: [
            Container(
              height: 54,
              width: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4BD),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.home_work_outlined,
                color: orange,
                size: 29,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stay at ethnic community',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Browse local hosting options and cultural home-stays.',
                    style: TextStyle(
                      color: textGrey,
                      fontSize: 12.5,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget stayImage(Map<String, dynamic> stay) {
    final imageUrl = stay['image_url']?.toString().trim();

    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        height: 74,
        width: 74,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4EA),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(
          Icons.home_work_outlined,
          color: darkGreen,
          size: 31,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.network(
        imageUrl,
        height: 74,
        width: 74,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            height: 74,
            width: 74,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4EA),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.broken_image_outlined,
              color: darkGreen,
              size: 31,
            ),
          );
        },
      ),
    );
  }

  Widget stayCard(Map<String, dynamic> stay) {
    return GestureDetector(
      onTap: () {
        showStayDetails(stay);
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            stayImage(stay),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    safeText(stay['title'], 'Community Stay'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${safeText(stay['community'], 'Community')} • ${safeText(stay['location'], 'Location')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textGrey,
                      fontSize: 12.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Text(
                        '৳ ${formatPrice(stay['price_per_night'])}/night',
                        style: TextStyle(
                          color: darkGreen,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${safeText(stay['guest_capacity'], '0')} guests',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget stayListSection() {
    if (staysLoading) {
      return Padding(
        padding: const EdgeInsets.only(top: 42),
        child: Center(
          child: CircularProgressIndicator(
            color: darkGreen,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Stays',
            style: TextStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          if (stays.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                'No approved stay listings yet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textGrey,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            for (final stay in stays) stayCard(stay),
        ],
      ),
    );
  }

  Widget stayInfoRow({
    required String title,
    required String value,
    Color? valueColor,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textGrey,
                fontSize: 13.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            ':',
            style: TextStyle(
              color: textGrey,
              fontSize: 13.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              value,
              softWrap: true,
              style: TextStyle(
                color: valueColor ?? textDark,
                fontSize: 13.7,
                height: 1.3,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void showStayDetails(Map<String, dynamic> stay) {
    final description = safeText(stay['description'], 'No details added');

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
          decoration: const BoxDecoration(
            color: Color(0xFFFCFCFA),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  height: 5,
                  width: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  safeText(stay['title'], 'Community Stay'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF0E1A36),
                    fontSize: 22,
                    height: 1.25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 22),
                stayInfoRow(
                  title: 'Community',
                  value: safeText(stay['community'], 'Unknown'),
                ),
                stayInfoRow(
                  title: 'Location',
                  value: safeText(stay['location'], 'Unknown'),
                ),
                stayInfoRow(
                  title: 'Price',
                  value: '৳ ${formatPrice(stay['price_per_night'])}/night',
                  valueColor: darkGreen,
                ),
                stayInfoRow(
                  title: 'Guests',
                  value: safeText(stay['guest_capacity'], '0'),
                ),
                stayInfoRow(
                  title: 'Host',
                  value: hostName(stay),
                ),
                stayInfoRow(
                  title: 'Phone',
                  value: hostPhone(stay),
                ),
                stayInfoRow(
                  title: 'Email',
                  value: hostEmail(stay),
                ),
                stayInfoRow(
                  title: 'Details',
                  value: description,
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4EA),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: darkGreen,
                        size: 21,
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          'Contact the host directly before confirming your stay.',
                          style: TextStyle(
                            color: darkGreen,
                            fontSize: 13,
                            height: 1.35,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void openAddStayPage() async {
    if (communityLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait, loading your community'),
        ),
      );
      return;
    }

    if (!canHostStay) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Only community users can add hosting'),
        ),
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddStayPage(
          userCommunity: userCommunity,
        ),
      ),
    );

    if (result == true) {
      fetchApprovedStays();
    }
  }

  Widget addHostingButton() {
    if (communityLoading || !canHostStay) {
      return const SizedBox(height: 34);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 10, 26, 34),
      child: SizedBox(
        height: 54,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: openAddStayPage,
          style: ElevatedButton.styleFrom(
            backgroundColor: darkGreen,
            elevation: 4,
            shadowColor: darkGreen.withOpacity(0.25),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_home_work_outlined,
                color: Colors.white,
                size: 24,
              ),
              SizedBox(width: 10),
              Text(
                'Add Hosting',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget notAllowedBox() {
    if (communityLoading || canHostStay) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 14, 26, 34),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1E3),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFFE2C2)),
        ),
        child: Text(
          'Only Chakma, Marma, and Garo community users can add stay hosting.',
          style: TextStyle(
            color: textDark,
            fontSize: 13.5,
            height: 1.35,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFCFA),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 390,
            height: double.infinity,
            child: RefreshIndicator(
              color: darkGreen,
              onRefresh: fetchApprovedStays,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    headerSection(),
                    introCard(),
                    stayListSection(),
                    addHostingButton(),
                    notAllowedBox(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AddStayPage extends StatefulWidget {
  final String userCommunity;

  const AddStayPage({
    super.key,
    required this.userCommunity,
  });

  @override
  State<AddStayPage> createState() => _AddStayPageState();
}

class _AddStayPageState extends State<AddStayPage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);
  final Color orange = const Color(0xFFD97706);

  final SupabaseClient supabase = Supabase.instance.client;
  final ImagePicker imagePicker = ImagePicker();

  final titleController = TextEditingController();
  final locationController = TextEditingController();
  final priceController = TextEditingController();
  final guestController = TextEditingController();
  final phoneController = TextEditingController();
  final descriptionController = TextEditingController();

  Uint8List? selectedImageBytes;
  String? selectedImageName;

  bool imagePicking = false;
  bool isSubmitting = false;

  @override
  void dispose() {
    titleController.dispose();
    locationController.dispose();
    priceController.dispose();
    guestController.dispose();
    phoneController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  String getImageContentType(String fileName) {
    final lowerName = fileName.toLowerCase();

    if (lowerName.endsWith('.png')) {
      return 'image/png';
    } else if (lowerName.endsWith('.webp')) {
      return 'image/webp';
    } else {
      return 'image/jpeg';
    }
  }

  String getImageExtension(String fileName) {
    final lowerName = fileName.toLowerCase();

    if (lowerName.endsWith('.png')) {
      return 'png';
    } else if (lowerName.endsWith('.webp')) {
      return 'webp';
    } else {
      return 'jpg';
    }
  }

  Future<void> pickStayImage() async {
    try {
      setState(() {
        imagePicking = true;
      });

      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) {
        if (!mounted) return;

        setState(() {
          imagePicking = false;
        });
        return;
      }

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        selectedImageBytes = bytes;
        selectedImageName = image.name;
        imagePicking = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        imagePicking = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Image pick failed: $e'),
        ),
      );
    }
  }

  Future<void> submitStay() async {
    final title = titleController.text.trim();
    final location = locationController.text.trim();
    final priceText = priceController.text.trim();
    final guestText = guestController.text.trim();
    final phone = phoneController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty ||
        location.isEmpty ||
        priceText.isEmpty ||
        guestText.isEmpty ||
        phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
        ),
      );
      return;
    }

    final price = double.tryParse(priceText);
    final guests = int.tryParse(guestText);

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid price'),
        ),
      );
      return;
    }

    if (guests == null || guests <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid guest capacity'),
        ),
      );
      return;
    }

    if (selectedImageBytes == null || selectedImageName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload stay image'),
        ),
      );
      return;
    }

    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must login first'),
        ),
      );
      return;
    }

    try {
      setState(() {
        isSubmitting = true;
      });

      final extension = getImageExtension(selectedImageName!);
      final contentType = getImageContentType(selectedImageName!);
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${user.id}.$extension';

      final imagePath = '${user.id}/$fileName';

      await supabase.storage.from('stay-images').uploadBinary(
            imagePath,
            selectedImageBytes!,
            fileOptions: FileOptions(
              contentType: contentType,
              upsert: false,
            ),
          );

      final imageUrl =
          supabase.storage.from('stay-images').getPublicUrl(imagePath);

      await supabase.from('stays').insert({
        'host_id': user.id,
        'title': title,
        'community': widget.userCommunity,
        'location': location,
        'price_per_night': price,
        'guest_capacity': guests,
        'contact_phone': phone,
        'description': description.isEmpty ? null : description,
        'image_url': imageUrl,
        'image_path': imagePath,
        'status': 'pending',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stay hosting submitted for admin approval'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Submit failed: $e'),
        ),
      );
    }
  }

  Widget headerSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 34, 26, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context, false);
            },
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4EA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: darkGreen,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Add Hosting',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: darkGreen,
                fontSize: 27,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget introCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8EC),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFFFE0B8)),
        ),
        child: Row(
          children: [
            Container(
              height: 54,
              width: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4BD),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.add_home_work_outlined,
                color: orange,
                size: 29,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Submit hosting option',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Your stay will be reviewed by admin before publishing.',
                    style: TextStyle(
                      color: textGrey,
                      fontSize: 12.5,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget communityBox() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Community',
            style: TextStyle(
              color: textDark,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 56,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4EA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: darkGreen.withOpacity(0.14),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: darkGreen,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.userCommunity,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: darkGreen,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget imageUploadBox() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: imagePicking || isSubmitting ? null : pickStayImage,
        child: Container(
          height: 178,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF4EA),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: darkGreen.withOpacity(0.18),
            ),
          ),
          child: imagePicking
              ? Center(
                  child: CircularProgressIndicator(
                    color: darkGreen,
                  ),
                )
              : selectedImageBytes == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          color: darkGreen,
                          size: 44,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Upload Stay Image',
                          style: TextStyle(
                            color: darkGreen,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Tap to choose image from device',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.memory(
                            selectedImageBytes!,
                            height: 178,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.55),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    selectedImageName ?? 'Selected image',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Change',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }

  Widget inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: textDark,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            enabled: !isSubmitting,
            style: TextStyle(
              color: textDark,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: textGrey.withOpacity(0.75),
                fontSize: 14,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: maxLines == 1 ? 16 : 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Colors.grey.shade200,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: darkGreen,
                  width: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget formSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 0),
      child: Column(
        children: [
          inputField(
            label: 'Stay Title',
            hint: 'Example: Chakma Village Homestay',
            controller: titleController,
          ),
          communityBox(),
          inputField(
            label: 'Location',
            hint: 'Example: Rangamati, Sajek, Bandarban',
            controller: locationController,
          ),
          inputField(
            label: 'Price Per Night',
            hint: 'Example: 1200',
            controller: priceController,
            keyboardType: TextInputType.number,
          ),
          inputField(
            label: 'Guest Capacity',
            hint: 'Example: 3',
            controller: guestController,
            keyboardType: TextInputType.number,
          ),
          inputField(
            label: 'Contact Phone',
            hint: 'Example: 01XXXXXXXXX',
            controller: phoneController,
            keyboardType: TextInputType.phone,
          ),
          imageUploadBox(),
          inputField(
            label: 'Hosting Details (Optional)',
            hint: 'Write about room, food, family stay, culture experience...',
            controller: descriptionController,
            maxLines: 4,
          ),
        ],
      ),
    );
  }

  Widget submitButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 8, 26, 34),
      child: SizedBox(
        height: 56,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: isSubmitting ? null : submitStay,
          style: ElevatedButton.styleFrom(
            backgroundColor: darkGreen,
            disabledBackgroundColor: darkGreen.withOpacity(0.55),
            elevation: 5,
            shadowColor: darkGreen.withOpacity(0.25),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: isSubmitting
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.4,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                    SizedBox(width: 9),
                    Text(
                      'Submit Hosting',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFCFA),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 390,
            height: double.infinity,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  headerSection(),
                  introCard(),
                  formSection(),
                  submitButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}