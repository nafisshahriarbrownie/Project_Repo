import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/loginPage.dart';
import 'homePage.dart';
import 'vaultPage.dart';
import 'marketplacePage.dart';
import 'communityPage.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);
  final Color orange = const Color(0xFFD97706);

  final SupabaseClient supabase = Supabase.instance.client;
  final ImagePicker imagePicker = ImagePicker();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final communityController = TextEditingController();

  bool loading = true;
  bool saving = false;
  bool imagePicking = false;
  bool logoutLoading = false;

  String? avatarUrl;
  String? avatarPath;

  Uint8List? selectedImageBytes;
  String? selectedImageName;

  @override
  void initState() {
    super.initState();
    loadProfileData();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    communityController.dispose();
    super.dispose();
  }

  String safeText(dynamic value, String fallback) {
    final text = value?.toString().trim();

    if (text == null || text.isEmpty) {
      return fallback;
    }

    return text;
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

  Future<void> loadProfileData() async {
    try {
      setState(() {
        loading = true;
      });

      final user = supabase.auth.currentUser;

      if (user == null) {
        if (!mounted) return;

        setState(() {
          loading = false;
        });

        return;
      }

      final data = await supabase
          .from('profiles')
          .select(
            'id, name, phone, email, community, role, avatar_url, avatar_path, created_at',
          )
          .eq('id', user.id)
          .single();

      if (!mounted) return;

      nameController.text = safeText(data['name'], '');
      phoneController.text = safeText(data['phone'], '');
      emailController.text = safeText(data['email'], user.email ?? '');
      communityController.text = safeText(data['community'], 'General User');

      setState(() {
        avatarUrl = data['avatar_url']?.toString();
        avatarPath = data['avatar_path']?.toString();
        selectedImageBytes = null;
        selectedImageName = null;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load profile: $e'),
        ),
      );
    }
  }

  Future<void> pickProfileImage() async {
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

  Future<Map<String, String?>> uploadProfileImage(String userId) async {
    if (selectedImageBytes == null || selectedImageName == null) {
      return {
        'avatar_url': avatarUrl,
        'avatar_path': avatarPath,
      };
    }

    final extension = getImageExtension(selectedImageName!);
    final contentType = getImageContentType(selectedImageName!);

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_profile.$extension';

    final newPath = '$userId/$fileName';

    await supabase.storage.from('profile-images').uploadBinary(
          newPath,
          selectedImageBytes!,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: false,
          ),
        );

    final newUrl = supabase.storage.from('profile-images').getPublicUrl(newPath);

    if (avatarPath != null && avatarPath!.trim().isNotEmpty) {
      try {
        await supabase.storage.from('profile-images').remove([
          avatarPath!,
        ]);
      } catch (_) {}
    }

    return {
      'avatar_url': newUrl,
      'avatar_path': newPath,
    };
  }

  Future<void> saveProfile() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must login first'),
        ),
      );
      return;
    }

    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name cannot be empty'),
        ),
      );
      return;
    }

    try {
      setState(() {
        saving = true;
      });

      final imageData = await uploadProfileImage(user.id);

      await supabase.from('profiles').update({
        'name': name,
        'phone': phone,
        'avatar_url': imageData['avatar_url'],
        'avatar_path': imageData['avatar_path'],
      }).eq('id', user.id);

      if (!mounted) return;

      setState(() {
        avatarUrl = imageData['avatar_url'];
        avatarPath = imageData['avatar_path'];
        selectedImageBytes = null;
        selectedImageName = null;
        saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $e'),
        ),
      );
    }
  }

  Future<void> logoutUser() async {
    try {
      setState(() {
        logoutLoading = true;
      });

      await supabase.auth.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        logoutLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $e'),
        ),
      );
    }
  }

  Widget headerSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 34, 26, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Profile',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: darkGreen,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
          GestureDetector(
            onTap: loading || saving ? null : loadProfileData,
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4EA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.refresh_rounded,
                color: darkGreen,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget profileImageSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            GestureDetector(
              onTap: imagePicking || saving ? null : pickProfileImage,
              child: Stack(
                children: [
                  Container(
                    height: 112,
                    width: 112,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF4EA),
                      borderRadius: BorderRadius.circular(38),
                      border: Border.all(
                        color: darkGreen.withOpacity(0.15),
                        width: 1.4,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(38),
                      child: imagePicking
                          ? Center(
                              child: CircularProgressIndicator(
                                color: darkGreen,
                                strokeWidth: 2.4,
                              ),
                            )
                          : selectedImageBytes != null
                              ? Image.memory(
                                  selectedImageBytes!,
                                  fit: BoxFit.cover,
                                )
                              : avatarUrl != null && avatarUrl!.isNotEmpty
                                  ? Image.network(
                                      avatarUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) {
                                        return Icon(
                                          Icons.person_rounded,
                                          color: darkGreen,
                                          size: 55,
                                        );
                                      },
                                    )
                                  : Icon(
                                      Icons.person_rounded,
                                      color: darkGreen,
                                      size: 55,
                                    ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: 34,
                      width: 34,
                      decoration: BoxDecoration(
                        color: darkGreen,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 3,
                        ),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              nameController.text.trim().isEmpty
                  ? 'User'
                  : nameController.text.trim(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textDark,
                fontSize: 21,
                height: 1.15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              emailController.text.trim().isEmpty
                  ? 'No email'
                  : emailController.text.trim(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textGrey,
                fontSize: 13.2,
                height: 1.25,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: darkGreen.withOpacity(0.10),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: darkGreen.withOpacity(0.16),
                ),
              ),
              child: Text(
                communityController.text.trim().isEmpty
                    ? 'General User'
                    : communityController.text.trim(),
                style: TextStyle(
                  color: darkGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget inputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    bool enabled = true,
    String? helperText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        enabled: enabled && !saving,
        keyboardType: keyboardType,
        onChanged: (_) {
          setState(() {});
        },
        style: TextStyle(
          color: enabled ? textDark : textGrey,
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helperText,
          helperStyle: TextStyle(
            color: textGrey,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(
            icon,
            color: enabled ? darkGreen : textGrey,
            size: 21,
          ),
          filled: true,
          fillColor: enabled ? Colors.white : const Color(0xFFF2F3F2),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          labelStyle: TextStyle(
            color: enabled ? darkGreen : textGrey,
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
          ),
          hintStyle: TextStyle(
            color: textGrey.withOpacity(0.75),
            fontSize: 13.5,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade300),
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
    );
  }

  Widget editInfoSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Edit Information',
            style: TextStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          inputField(
            label: 'Name',
            controller: nameController,
            icon: Icons.person_outline_rounded,
            hint: 'Enter your name',
          ),
          inputField(
            label: 'Phone',
            controller: phoneController,
            icon: Icons.phone_outlined,
            hint: 'Enter your phone number',
            keyboardType: TextInputType.phone,
          ),
          inputField(
            label: 'Email',
            controller: emailController,
            icon: Icons.lock_outline_rounded,
            hint: 'Email',
            enabled: false,
            helperText: 'Email cannot be edited',
          ),
          inputField(
            label: 'Community',
            controller: communityController,
            icon: Icons.lock_outline_rounded,
            hint: 'Community',
            enabled: false,
            helperText: 'Community cannot be edited',
          ),
        ],
      ),
    );
  }

  Widget noticeBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 6, 26, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8EC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: orange.withOpacity(0.16),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: orange,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Only your profile picture, name and phone number can be updated. Email and community are locked.',
                style: TextStyle(
                  color: orange,
                  fontSize: 13.2,
                  height: 1.35,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget saveButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 20, 26, 0),
      child: SizedBox(
        height: 54,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: saving ? null : saveProfile,
          style: ElevatedButton.styleFrom(
            backgroundColor: darkGreen,
            disabledBackgroundColor: darkGreen.withOpacity(0.55),
            elevation: 4,
            shadowColor: darkGreen.withOpacity(0.25),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: saving
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.4,
                  ),
                )
              : const Text(
                  'Save Changes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
        ),
      ),
    );
  }

  Widget logoutButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 14, 26, 120),
      child: SizedBox(
        height: 54,
        width: double.infinity,
        child: OutlinedButton(
          onPressed: logoutLoading ? null : logoutUser,
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: Colors.red.shade700,
              width: 1.3,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: logoutLoading
              ? SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: Colors.red.shade700,
                    strokeWidth: 2.4,
                  ),
                )
              : Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
        ),
      ),
    );
  }

  Widget bottomNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool active = index == 4;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const HomePage(),
              ),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const VaultPage(),
              ),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const MarketplacePage(),
              ),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const CommunityPage(),
              ),
            );
          }
        },
        child: SizedBox(
          height: 62,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: active ? darkGreen : textGrey,
                size: 25,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  color: active ? darkGreen : textGrey,
                  fontSize: 10,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget bottomNavigation() {
    return Positioned(
      left: 14,
      right: 14,
      bottom: 20,
      child: Container(
        height: 78,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            bottomNavItem(
              index: 0,
              icon: Icons.home_outlined,
              label: 'Home',
            ),
            bottomNavItem(
              index: 1,
              icon: Icons.center_focus_strong_outlined,
              label: 'Vault',
            ),
            bottomNavItem(
              index: 2,
              icon: Icons.storefront,
              label: 'Market',
            ),
            bottomNavItem(
              index: 3,
              icon: Icons.groups_2_outlined,
              label: 'Community',
            ),
            bottomNavItem(
              index: 4,
              icon: Icons.person_outline,
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget pageContent() {
    if (loading) {
      return Center(
        child: CircularProgressIndicator(
          color: darkGreen,
        ),
      );
    }

    return RefreshIndicator(
      color: darkGreen,
      onRefresh: loadProfileData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            headerSection(),
            profileImageSection(),
            editInfoSection(),
            noticeBox(),
            saveButton(),
            logoutButton(),
          ],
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
            child: Stack(
              children: [
                pageContent(),
                bottomNavigation(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}