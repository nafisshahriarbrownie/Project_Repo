import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'homePage.dart';
import 'vaultPage.dart';
import 'addProductPage.dart';
import 'stayHostingPage.dart';
import 'communityPage.dart';
import 'profilePage.dart';

class MarketplacePage extends StatefulWidget {
  const MarketplacePage({super.key});

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);
  final Color purple = const Color(0xFF44104A);

  final SupabaseClient supabase = Supabase.instance.client;

  String selectedCategory = 'All';
  String userCommunity = 'General User';

  bool communityLoading = true;
  bool productsLoading = true;

  final searchController = TextEditingController();

  List<Map<String, dynamic>> products = [];
  Map<String, Map<String, dynamic>> artisanProfiles = {};

  bool get canAddProduct {
    return userCommunity == 'Chakma' ||
        userCommunity == 'Marma' ||
        userCommunity == 'Garo';
  }

  final List<String> categories = [
    'All',
    'Clothing',
    'Jewelry',
    'Bamboo',
    'Pottery',
    'Weaving',
  ];

  @override
  void initState() {
    super.initState();
    loadUserCommunity();
    fetchApprovedProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadUserCommunity() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        if (!mounted) return;

        setState(() {
          userCommunity = 'General User'; //if not able to find user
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
        userCommunity = data['community'] ?? 'General User';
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

  Future<void> fetchApprovedProducts() async {
    try {
      setState(() {
        productsLoading = true;
      });

      final data = await supabase
          .from('products')
          .select(
            'id, name, category, price, description, image_url, image_path, artisan_id, status, created_at',
          )
          .eq('status', 'approved')
          .order('created_at', ascending: false);

      final productList = List<Map<String, dynamic>>.from(data);

      final artisanIds = productList
          .map((item) => item['artisan_id']?.toString())
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toSet()
          .toList();

      final Map<String, Map<String, dynamic>> profileMap = {};

      if (artisanIds.isNotEmpty) {
        final profileData = await supabase
            .from('profiles')
            .select('id, name, email, phone, community, avatar_url')
            .inFilter('id', artisanIds);

        for (final profile in List<Map<String, dynamic>>.from(profileData)) {
          profileMap[profile['id'].toString()] = profile;
        }
      }

      if (!mounted) return;

      setState(() {
        products = productList;
        artisanProfiles = profileMap;
        productsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        productsLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load products: $e'),
        ),
      );
    }
  }

  String artisanName(Map<String, dynamic> product) {
    final artisanId = product['artisan_id']?.toString();

    if (artisanId == null) {
      return 'Unknown Artisan';
    }

    return artisanProfiles[artisanId]?['name']?.toString() ?? 'Unknown Artisan';
  }

  String artisanCommunity(Map<String, dynamic> product) {
    final artisanId = product['artisan_id']?.toString();

    if (artisanId == null) {
      return 'Unknown Community';
    }

    return artisanProfiles[artisanId]?['community']?.toString() ??
        'Unknown Community';
  }

  String breakText(String text) {
    return text.split('').join('\u200B');
  }

  List<Map<String, dynamic>> get filteredProducts {
    final search = searchController.text.trim().toLowerCase();

    return products.where((item) {
      final categoryMatch =
          selectedCategory == 'All' || item['category'] == selectedCategory;

      final name = item['name']?.toString().toLowerCase() ?? '';
      final category = item['category']?.toString().toLowerCase() ?? '';
      final artisan = artisanName(item).toLowerCase();

      final searchMatch = search.isEmpty ||
          name.contains(search) ||
          category.contains(search) ||
          artisan.contains(search);

      return categoryMatch && searchMatch;
    }).toList();
  }

  String formatPrice(dynamic price) {
    if (price == null) return '0';

    final priceText = price.toString();

    if (priceText.endsWith('.00')) {
      return priceText.replaceAll('.00', '');
    }

    return priceText;
  }

  Widget productImageBox(
    Map<String, dynamic> item, {
    double height = 118,
    double width = double.infinity,
    double radius = 19,
  }) {
    final imageUrl = item['image_url']?.toString().trim();

    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4EA),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(radius),
          ),
        ),
        child: Icon(
          Icons.image_not_supported_outlined,
          color: darkGreen,
          size: 42,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(radius),
      ),
      child: Image.network(
        imageUrl,
        height: height,
        width: width,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;

          return Container(
            height: height,
            width: width,
            color: const Color(0xFFEFF4EA),
            child: Center(
              child: CircularProgressIndicator(
                color: darkGreen,
                strokeWidth: 2,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: width,
            color: const Color(0xFFEFF4EA),
            child: Icon(
              Icons.broken_image_outlined,
              color: darkGreen,
              size: 42,
            ),
          );
        },
      ),
    );
  }

  Widget myListingText() {
    return Text(
      'My Listing',
      style: TextStyle(
        color: darkGreen,
        fontSize: 11.5,
        height: 1,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget listedByArtisanText() {
    return const Text(
      'Listed by Artisan',
      style: TextStyle(
        color: Color(0xFFD97706),
        fontSize: 11.5,
        height: 1,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget productInfoRow({
    required String title,
    required String value,
    Color? valueColor,
    double valueSize = 14,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textGrey,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            ':',
            style: TextStyle(
              color: textGrey,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: valueColor ?? textDark,
                fontSize: valueSize,
                height: 1.25,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget artisanAvatar(String? avatarUrl) {
    final url = avatarUrl?.trim() ?? '';

    if (url.isEmpty) {
      return CircleAvatar(
        radius: 24,
        backgroundColor: const Color(0xFFEFF4EA),
        child: Icon(
          Icons.person_rounded,
          color: darkGreen,
          size: 27,
        ),
      );
    }

    return CircleAvatar(
      radius: 24,
      backgroundColor: const Color(0xFFEFF4EA),
      backgroundImage: NetworkImage(url),
      onBackgroundImageError: (_, __) {},
    );
  }

  void showProductDetails(Map<String, dynamic> item) {
    final currentUserId = supabase.auth.currentUser?.id;
    final bool isMyProduct = item['artisan_id']?.toString() == currentUserId;

    final artisanId = item['artisan_id']?.toString();

    final artisan = artisanId == null
        ? <String, dynamic>{}
        : artisanProfiles[artisanId] ?? <String, dynamic>{};

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        final description = item['description']?.toString().trim() ?? '';

        final artisanNameText = artisan['name']?.toString() ?? artisanName(item);
        final artisanCommunityText =
            artisan['community']?.toString() ?? artisanCommunity(item);
        final artisanPhone = artisan['phone']?.toString() ?? 'No phone added';
        final artisanEmail = artisan['email']?.toString() ?? 'No email added';
        final artisanAvatarUrl = artisan['avatar_url']?.toString();

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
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
              mainAxisSize: MainAxisSize.min,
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
                  item['name']?.toString() ?? 'No Name',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF0E1A36),
                    fontSize: 22,
                    height: 1.25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                isMyProduct ? myListingText() : listedByArtisanText(),
                const SizedBox(height: 22),
                productInfoRow(
                  title: 'Category',
                  value: item['category']?.toString() ?? 'Unknown',
                ),
                const SizedBox(height: 10),
                productInfoRow(
                  title: 'Price',
                  value: '৳ ${formatPrice(item['price'])}',
                  valueColor: darkGreen,
                  valueSize: 18,
                ),
                const SizedBox(height: 10),
                productInfoRow(
                  title: 'Artisan',
                  value: artisanNameText,
                ),
                const SizedBox(height: 10),
                productInfoRow(
                  title: 'Community',
                  value: artisanCommunityText,
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  productInfoRow(
                    title: 'Details',
                    value: description,
                    valueSize: 13.5,
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4EA),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: darkGreen.withOpacity(0.10),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: darkGreen,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Contact details are shown below for direct communication.',
                          style: TextStyle(
                            color: darkGreen,
                            fontSize: 13.2,
                            height: 1.35,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Lister Contact',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      artisanAvatar(artisanAvatarUrl),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              artisanNameText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textDark,
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              artisanCommunityText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: darkGreen,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                productInfoRow(
                  title: 'Phone',
                  value: artisanPhone,
                ),
                const SizedBox(height: 10),
                productInfoRow(
                  title: 'Email',
                  value: breakText(artisanEmail),
                  valueSize: 13.2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> handleAddProduct() async {
    if (!canAddProduct) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Only community users can add products.'),
        ),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddProductPage(),
      ),
    );

    fetchApprovedProducts();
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
              'Marketplace',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: TextStyle(
                color: darkGreen,
                fontSize: 29,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Support ethnic artisans directly',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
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

  Widget searchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search_rounded,
              color: textGrey,
              size: 27,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {});
                },
                style: TextStyle(
                  color: textDark,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search handmade products...',
                  hintStyle: TextStyle(
                    color: textGrey,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget categorySection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 0),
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
            width: double.infinity,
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
                    child: Row(
                      children: [
                        if (category == 'All') ...[
                          Icon(
                            Icons.grid_view_rounded,
                            size: 18,
                            color: darkGreen,
                          ),
                          const SizedBox(width: 9),
                        ],
                        Text(
                          category,
                          style: TextStyle(
                            color: textDark,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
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

  Widget staySection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 0),
      child: Container(
        height: 190,
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1E3),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFFFE2C2)),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -6,
              bottom: 8,
              child: Icon(
                Icons.home_work_rounded,
                color: const Color(0xFFE58A22).withOpacity(0.17),
                size: 88,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 26,
                  width: 66,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD9A8),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Stay',
                    style: TextStyle(
                      color: Color(0xFFD97706),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Stay at Ethnic\nCommunity',
                  style: TextStyle(
                    color: purple,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    height: 1.02,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Local hosting options\ninside ethnic communities.',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 12.2,
                    height: 1.15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StayHostingPage(),
                      ),
                    );
                  },
                  child: Container(
                    height: 32,
                    width: 145,
                    decoration: BoxDecoration(
                      color: purple,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.home_outlined,
                          color: Colors.white,
                          size: 15,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Browse Options',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.3,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget productGrid() {
    final data = filteredProducts;

    if (productsLoading) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Center(
          child: CircularProgressIndicator(
            color: darkGreen,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 18, 26, 0),
      child: Column(
        children: [
          if (data.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Text(
                products.isEmpty
                    ? 'No approved products yet'
                    : 'No products found',
                style: TextStyle(
                  color: textGrey,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          for (int i = 0; i < data.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: productCard(data[i]),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: i + 1 < data.length
                        ? productCard(data[i + 1])
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget productCard(Map<String, dynamic> item) {
    final currentUserId = supabase.auth.currentUser?.id;
    final bool isMyProduct = item['artisan_id']?.toString() == currentUserId;

    return GestureDetector(
      onTap: () {
        showProductDetails(item);
      },
      child: Container(
        height: 248,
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            productImageBox(item),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 0),
              child: SizedBox(
                height: 36,
                child: Text(
                  item['name']?.toString() ?? 'No Name',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF0E1A36),
                    fontSize: 13.2,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 6, 11, 0),
              child: SizedBox(
                height: 18,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: isMyProduct ? myListingText() : listedByArtisanText(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 4, 11, 0),
              child: SizedBox(
                height: 18,
                child: Text(
                  artisanName(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 11.5,
                    height: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 0, 11, 13),
              child: Text(
                '৳ ${formatPrice(item['price'])}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: darkGreen,
                  fontSize: 15.2,
                  height: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget addProductButton() {
    if (communityLoading || !canAddProduct) {
      return const SizedBox(height: 112);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 0, 26, 112),
      child: SizedBox(
        height: 54,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: handleAddProduct,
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
                Icons.add_rounded,
                color: Colors.white,
                size: 28,
              ),
              SizedBox(width: 10),
              Text(
                'Add Product',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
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
    final bool active = index == 2;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const VaultPage()),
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
                RefreshIndicator(
                  color: darkGreen,
                  onRefresh: fetchApprovedProducts,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        headerSection(),
                        searchBox(),
                        categorySection(),
                        staySection(),
                        productGrid(),
                        addProductButton(),
                      ],
                    ),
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