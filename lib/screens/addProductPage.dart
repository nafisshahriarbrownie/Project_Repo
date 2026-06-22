import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'marketplacePage.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);
  final Color orange = const Color(0xFFD97706);

  final productNameController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();
  final SupabaseClient supabase = Supabase.instance.client;

  Uint8List? selectedImageBytes;
  String? selectedImageName;

  bool imagePicking = false;
  bool isSubmitting = false;

  String selectedCategory = 'Bamboo';

  final List<String> categories = [
    'Clothing',
    'Jewelry',
    'Bamboo',
    'Pottery',
    'Weaving',
  ];

  @override
  void dispose() {
    productNameController.dispose();
    priceController.dispose();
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

  Future<void> pickProductImage() async {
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

  Future<void> submitProduct() async {
    final name = productNameController.text.trim();
    final priceText = priceController.text.trim();
    final description = descriptionController.text.trim();

    if (name.isEmpty || priceText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter product name and price'),
        ),
      );
      return;
    }

    final price = double.tryParse(priceText);

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid price'),
        ),
      );
      return;
    }

    if (selectedImageBytes == null || selectedImageName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload product image'),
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

      await supabase.storage.from('product-images').uploadBinary(
            imagePath,
            selectedImageBytes!,
            fileOptions: FileOptions(
              contentType: contentType,
              upsert: false,
            ),
          );

      final imageUrl =
          supabase.storage.from('product-images').getPublicUrl(imagePath);

      await supabase.from('products').insert({
        'name': name,
        'category': selectedCategory,
        'price': price,
        'description': description.isEmpty ? null : description,
        'image_url': imageUrl,
        'image_path': imagePath,
        'artisan_id': user.id,
        'status': 'pending',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product submitted for admin approval'),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const MarketplacePage(),
        ),
      );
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
        crossAxisAlignment: CrossAxisAlignment.center,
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
              'Add Product',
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
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFFEFF4EA),
            child: Icon(
              Icons.person,
              color: darkGreen,
              size: 24,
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
                Icons.inventory_2_outlined,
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
                    'Submit handmade item',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Your product will be reviewed by admin before publishing.',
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

  Widget imageUploadBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 0),
      child: GestureDetector(
        onTap: imagePicking || isSubmitting ? null : pickProductImage,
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
                          'Upload Product Image',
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

  Widget categoryDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Product Category',
            style: TextStyle(
              color: textDark,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedCategory,
                isExpanded: true,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: darkGreen,
                ),
                dropdownColor: Colors.white,
                items: categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(
                      category,
                      style: TextStyle(
                        color: textDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: isSubmitting
                    ? null
                    : (value) {
                        if (value == null) return;

                        setState(() {
                          selectedCategory = value;
                        });
                      },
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
            label: 'Product Name',
            hint: 'Example: Handmade Bamboo Basket',
            controller: productNameController,
          ),
          categoryDropdown(),
          inputField(
            label: 'Price',
            hint: 'Example: 850',
            controller: priceController,
            keyboardType: TextInputType.number,
          ),
          inputField(
            label: 'Product Description (Optional)',
            hint: 'Write short details about your product',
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
          onPressed: isSubmitting ? null : submitProduct,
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
                      'Submit for Approval',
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
                  imageUploadBox(),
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