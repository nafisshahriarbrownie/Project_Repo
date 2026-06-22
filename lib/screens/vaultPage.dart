import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'homePage.dart';
import 'languageVaultPage.dart';
import 'culturalArchivePage.dart';
import 'livingWisdomPage.dart';
import 'ethnicCookbookPage.dart';
import 'marketplacePage.dart';
import 'communityPage.dart';
import 'profilePage.dart';

class VaultPage extends StatefulWidget {
  const VaultPage({super.key});

  @override
  State<VaultPage> createState() => _VaultPageState();
}

class _VaultPageState extends State<VaultPage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color orange = const Color(0xFFD97706);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);

  final SupabaseClient supabase = Supabase.instance.client;

  String selectedType = '';
  String selectedCommunity = 'Chakma';

  final titleController = TextEditingController();
  final categoryController = TextEditingController();
  final descriptionController = TextEditingController();
  final fullContentController = TextEditingController();

  final wordController = TextEditingController();
  final banglaController = TextEditingController();
  final englishController = TextEditingController();
  final noteController = TextEditingController();

  final ingredientsController = TextEditingController();
  final preparationController = TextEditingController();
  final culturalValueController = TextEditingController();

  Uint8List? selectedImageBytes;
  String? selectedImageName;

  bool submitting = false;

  @override
  void dispose() {
    titleController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    fullContentController.dispose();

    wordController.dispose();
    banglaController.dispose();
    englishController.dispose();
    noteController.dispose();

    ingredientsController.dispose();
    preparationController.dispose();
    culturalValueController.dispose();

    super.dispose();
  }

  void clearVaultForm() {
    selectedType = '';
    selectedCommunity = 'Chakma';

    titleController.clear();
    categoryController.clear();
    descriptionController.clear();
    fullContentController.clear();

    wordController.clear();
    banglaController.clear();
    englishController.clear();
    noteController.clear();

    ingredientsController.clear();
    preparationController.clear();
    culturalValueController.clear();

    selectedImageBytes = null;
    selectedImageName = null;
    submitting = false;
  }

  Future<void> pickVaultImage() async {
    final picker = ImagePicker();

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (picked == null) return;

    final bytes = await picked.readAsBytes();

    setState(() {
      selectedImageBytes = bytes;
      selectedImageName = picked.name;
    });
  }

  Future<Map<String, String>?> uploadVaultImage() async {
    if (selectedImageBytes == null) return null;

    final user = supabase.auth.currentUser;
    if (user == null) return null;

    final ext = selectedImageName?.split('.').last.toLowerCase() ?? 'png';

    final fileName =
        '${user.id}_${DateTime.now().millisecondsSinceEpoch}.$ext';

    final path = 'vault/$fileName';

    await supabase.storage.from('vault-submission-images').uploadBinary(
          path,
          selectedImageBytes!,
          fileOptions: FileOptions(
            contentType: ext == 'jpg' || ext == 'jpeg'
                ? 'image/jpeg'
                : ext == 'webp'
                    ? 'image/webp'
                    : 'image/png',
            upsert: true,
          ),
        );

    final publicUrl =
        supabase.storage.from('vault-submission-images').getPublicUrl(path);

    return {
      'image_url': publicUrl,
      'image_path': path,
    };
  }

  Future<void> submitVaultContent() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first.')),
      );
      return;
    }

    if (selectedType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select content type.')),
      );
      return;
    }

    if (selectedType == 'language') {
      if (wordController.text.trim().isEmpty ||
          banglaController.text.trim().isEmpty ||
          englishController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please fill word, Bangla and English meaning.'),
          ),
        );
        return;
      }
    } else {
      if (titleController.text.trim().isEmpty ||
          categoryController.text.trim().isEmpty ||
          descriptionController.text.trim().isEmpty ||
          selectedImageBytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please fill required fields and add image.'),
          ),
        );
        return;
      }
    }

    setState(() {
      submitting = true;
    });

    try {
      Map<String, String>? imageData;

      if (selectedType != 'language') {
        imageData = await uploadVaultImage();
      }

      final Map<String, dynamic> data = {
        'user_id': user.id,
        'content_type': selectedType,
        'community': selectedCommunity,
        'status': 'pending',
      };

      if (selectedType == 'language') {
        data.addAll({
          'word': wordController.text.trim(),
          'bangla_meaning': banglaController.text.trim(),
          'english_meaning': englishController.text.trim(),
          'language_note': noteController.text.trim(),
        });
      } else if (selectedType == 'ethnic_cookbook') {
        data.addAll({
          'title': titleController.text.trim(),
          'category': categoryController.text.trim(),
          'description': descriptionController.text.trim(),
          'full_content':
              '${ingredientsController.text.trim()}\n\n${preparationController.text.trim()}\n\n${culturalValueController.text.trim()}',
          'ingredients': ingredientsController.text.trim(),
          'preparation': preparationController.text.trim(),
          'cultural_value': culturalValueController.text.trim(),
          'image_url': imageData?['image_url'],
          'image_path': imageData?['image_path'],
        });
      } else {
        data.addAll({
          'title': titleController.text.trim(),
          'category': categoryController.text.trim(),
          'description': descriptionController.text.trim(),
          'full_content': fullContentController.text.trim(),
          'image_url': imageData?['image_url'],
          'image_path': imageData?['image_path'],
        });
      }

      await supabase.from('vault_submissions').insert(data);

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Submitted successfully. Waiting for admin approval.'),
        ),
      );

      setState(() {
        clearVaultForm();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submit failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          submitting = false;
        });
      }
    }
  }

  void showVaultSubmissionSheet() {
    clearVaultForm();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.78,
              minChildSize: 0.45,
              maxChildSize: 0.94,
              builder: (context, scrollController) {
                return Container(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFCFCFA),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            height: 5,
                            width: 48,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          selectedType.isEmpty
                              ? 'What do you want to preserve?'
                              : 'Submit Content',
                          style: TextStyle(
                            color: textDark,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (selectedType.isEmpty) ...[
                          submissionTypeCard(
                            title: 'Language Word',
                            subtitle:
                                'Add word, Bangla meaning and English meaning',
                            onTap: () {
                              setState(() {
                                selectedType = 'language';
                              });
                              setModalState(() {});
                            },
                          ),
                          submissionTypeCard(
                            title: 'Cultural Archive',
                            subtitle:
                                'Add festivals, rituals and cultural memories',
                            onTap: () {
                              setState(() {
                                selectedType = 'cultural_archive';
                              });
                              setModalState(() {});
                            },
                          ),
                          submissionTypeCard(
                            title: 'Living Wisdom',
                            subtitle: 'Add elder knowledge, values and stories',
                            onTap: () {
                              setState(() {
                                selectedType = 'living_wisdom';
                              });
                              setModalState(() {});
                            },
                          ),
                          submissionTypeCard(
                            title: 'Ethnic Cookbook',
                            subtitle:
                                'Add traditional dishes and food heritage',
                            onTap: () {
                              setState(() {
                                selectedType = 'ethnic_cookbook';
                              });
                              setModalState(() {});
                            },
                          ),
                        ] else ...[
                          communityDropdown(setModalState),
                          const SizedBox(height: 14),
                          if (selectedType == 'language') languageForm(),
                          if (selectedType == 'cultural_archive' ||
                              selectedType == 'living_wisdom')
                            normalContentForm(setModalState),
                          if (selectedType == 'ethnic_cookbook')
                            cookbookForm(setModalState),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: darkGreen,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: submitting
                                  ? null
                                  : () async {
                                      await submitVaultContent();
                                      setModalState(() {});
                                    },
                              child: Text(
                                submitting
                                    ? 'Submitting...'
                                    : 'Submit for Review',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget submissionTypeCard({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.025),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: textDark,
                fontSize: 15.8,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                color: textGrey,
                fontSize: 12.7,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget communityDropdown(StateSetter setModalState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCommunity,
          isExpanded: true,
          dropdownColor: Colors.white,
          items: ['Chakma', 'Marma', 'Garo'].map((value) {
            return DropdownMenuItem(
              value: value,
              child: Text(
                value,
                style: TextStyle(
                  color: textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              selectedCommunity = value;
            });
            setModalState(() {});
          },
        ),
      ),
    );
  }

  Widget inputField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(
          color: textDark,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: textGrey.withOpacity(0.75),
            fontSize: 13.5,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: darkGreen.withOpacity(0.6)),
          ),
        ),
      ),
    );
  }

  Widget imagePickerBox(StateSetter setModalState) {
    return GestureDetector(
      onTap: () async {
        await pickVaultImage();
        setModalState(() {});
      },
      child: Container(
        height: 118,
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: selectedImageBytes == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_outlined,
                    color: darkGreen,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add image',
                    style: TextStyle(
                      color: textGrey,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.memory(
                  selectedImageBytes!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
      ),
    );
  }

  Widget languageForm() {
    return Column(
      children: [
        inputField(controller: wordController, hint: 'Word'),
        inputField(controller: banglaController, hint: 'Bangla meaning'),
        inputField(controller: englishController, hint: 'English meaning'),
        inputField(
          controller: noteController,
          hint: 'Note / usage',
          maxLines: 3,
        ),
      ],
    );
  }

  Widget normalContentForm(StateSetter setModalState) {
    return Column(
      children: [
        inputField(controller: titleController, hint: 'Title'),
        inputField(controller: categoryController, hint: 'Category'),
        inputField(
          controller: descriptionController,
          hint: 'Short description',
          maxLines: 3,
        ),
        inputField(
          controller: fullContentController,
          hint: 'Full story / details',
          maxLines: 6,
        ),
        imagePickerBox(setModalState),
      ],
    );
  }

  Widget cookbookForm(StateSetter setModalState) {
    return Column(
      children: [
        inputField(controller: titleController, hint: 'Dish name'),
        inputField(controller: categoryController, hint: 'Category'),
        inputField(
          controller: descriptionController,
          hint: 'Short description',
          maxLines: 3,
        ),
        inputField(
          controller: ingredientsController,
          hint: 'Common ingredients',
          maxLines: 4,
        ),
        inputField(
          controller: preparationController,
          hint: 'Preparation style',
          maxLines: 4,
        ),
        inputField(
          controller: culturalValueController,
          hint: 'Cultural value',
          maxLines: 4,
        ),
        imagePickerBox(setModalState),
      ],
    );
  }

  Widget headerSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 34, 26, 0),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vault',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: darkGreen,
                fontSize: 29,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Preserve. Discover. Pass On.',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textGrey,
                fontSize: 15,
                height: 1.25,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget vaultLogo(String image) {
    return Image.asset(
      image,
      height: 48,
      width: 48,
      fit: BoxFit.contain,
      cacheWidth: 120,
      cacheHeight: 120,
      filterQuality: FilterQuality.medium,
    );
  }

  Widget vaultCard({
    required String image,
    required String title,
    required String subtitle,
    required Color titleColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 164,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            vaultLogo(image),
            const SizedBox(height: 14),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: titleColor,
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textDark,
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget cardGrid() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: vaultCard(
                  image: 'assets/images/language_vault.png',
                  title: 'Language Vault',
                  subtitle: 'Words, scripts and oral traditions',
                  titleColor: darkGreen,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LanguageVaultPage(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: vaultCard(
                  image: 'assets/images/culturalarchive_vault.png',
                  title: 'Cultural Archive',
                  subtitle: 'Festivals, traditions and cultural memories',
                  titleColor: orange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CulturalArchivePage(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: vaultCard(
                  image: 'assets/images/livingwisdom_vault.png',
                  title: 'Living Wisdom',
                  subtitle: 'Stories, knowledge and elder values',
                  titleColor: darkGreen,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LivingWisdomPage(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: vaultCard(
                  image: 'assets/images/cooking_vault.png',
                  title: 'Ethnic Cookbook',
                  subtitle: 'Traditional recipes and food heritage',
                  titleColor: orange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EthnicCookbookPage(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget addContentCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 14, 26, 112),
      child: Container(
        height: 104,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.025),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/images/pottery_vault.png',
              height: 62,
              width: 62,
              fit: BoxFit.contain,
              cacheWidth: 180,
              cacheHeight: 180,
              filterQuality: FilterQuality.medium,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'Share & Preserve\nHeritage',
                style: TextStyle(
                  color: darkGreen,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  height: 1.25,
                ),
              ),
            ),
            GestureDetector(
              onTap: showVaultSubmissionSheet,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: darkGreen,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Row(
                  children: [
                    Text(
                      'Add',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 7),
                    Icon(
                      Icons.add_circle_outline,
                      color: Colors.white,
                      size: 21,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget bottomNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool active = index == 1;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MarketplacePage()),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const CommunityPage()),
            );
          } else if (index == 4) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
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
              icon: Icons.storefront_outlined,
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
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      headerSection(),
                      cardGrid(),
                      addContentCard(),
                    ],
                  ),
                ),
                bottomNavigation(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}