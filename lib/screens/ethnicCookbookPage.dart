import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'homePage.dart';
import 'vaultPage.dart';
import 'marketplacePage.dart';
import 'communityPage.dart';
import 'profilePage.dart';

class EthnicCookbookPage extends StatefulWidget {
  const EthnicCookbookPage({super.key});

  @override
  State<EthnicCookbookPage> createState() => _EthnicCookbookPageState();
}

class _EthnicCookbookPageState extends State<EthnicCookbookPage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color orange = const Color(0xFFD97706);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);

  final SupabaseClient supabase = Supabase.instance.client;

  String selectedCommunity = 'Chakma';

  bool loadingApprovedDishes = false;
  List<Map<String, String>> approvedDishes = [];

  final List<Map<String, String>> dishes = [
    {
      'community': 'Chakma',
      'title': 'Pajon / Pachon',
      'category': 'Festival Food',
      'image': 'assets/images/cookBook/Pajon.png',
      'imageType': 'asset',
      'description':
          'A special Chakma mixed vegetable dish often connected with Bizu festival.',
      'full':
          'Pajon, also spelled Pachon, is one of the most meaningful traditional dishes of the Chakma community. It is especially connected with Bizu, the Chakma New Year festival. This dish is usually made with many types of vegetables, bamboo shoots, leafy greens, roots, and sometimes dried fish or shrimp.\n\nCommon ingredients: Bamboo shoot, pumpkin, brinjal, green papaya, leafy vegetables, beans, potato, turmeric, green chili, salt, dried fish or shrimp paste if preferred.\n\nPreparation style: Vegetables are cleaned and cut into small pieces. Hard vegetables are cooked first, then softer vegetables and leafy greens are added later. The dish is usually cooked with simple spices so that the natural taste of the vegetables remains strong.\n\nCultural value: Pajon preserves the Chakma idea of community food. It teaches that many small natural ingredients can come together to create one meaningful dish.',
    },
    {
      'community': 'Chakma',
      'title': 'Bamboo Shoot Dish',
      'category': 'Traditional Vegetable Dish',
      'image': 'assets/images/cookBook/Bamboo Shoot Dish.png',
      'imageType': 'asset',
      'description':
          'A traditional Chakma bamboo shoot dish reflecting forest food wisdom.',
      'full':
          'Bhaz-chuu-ryì is a traditional Chakma bamboo shoot dish. Bamboo shoot is an important ingredient in Chakma food culture. This dish shows how one natural material can become part of daily living in many ways.\n\nCommon ingredients: Bamboo shoot, lentils or fish, onion, garlic, turmeric, green chili, salt, dried shrimp or fish paste if used.\n\nPreparation style: Bamboo shoots are usually cleaned and boiled first to reduce their strong smell and bitterness. Then they are cooked with lentils, fish, or spices. Some versions are dry, while some are slightly soupy and eaten with rice.\n\nCultural value: This dish represents the Chakma community’s close relationship with bamboo and forest-based food.',
    },
    {
      'community': 'Chakma',
      'title': 'Khola Maach',
      'category': 'Fish Dish',
      'image': 'assets/images/cookBook/Khola Maach.png',
      'imageType': 'asset',
      'description':
          'A simple Chakma one-pot fish dish cooked with minimal ingredients.',
      'full':
          'Khola Maach is a simple Chakma-style one-pot fish dish. Khola is described as a Chakma way of one-pot cooking, where dishes are cooked with minimal ingredients and served with rice.\n\nCommon ingredients: Fish, water, green chili, salt, garlic or onion if preferred, local herbs or leaves if available.\n\nPreparation style: Fish and basic ingredients are placed together in one pot. The dish is slowly simmered until the fish becomes soft and the flavor mixes with the water and spices.\n\nCultural value: Khola Maach shows the beauty of simple cooking. It preserves the idea that traditional food does not always need many spices or complex preparation.',
    },
    {
      'community': 'Chakma',
      'title': 'Hattol Biji Huro Aera',
      'category': 'Meat Dish',
      'image': 'assets/images/cookBook/Hattol Biji Huro Aera.png',
      'imageType': 'asset',
      'description':
          'A hill-style chicken curry cooked with jackfruit seeds and local spices.',
      'full':
          'Hattol Biji Huro Aera is a flavorful chicken curry cooked with jackfruit seeds. It is part of the hill food tradition where local seasonal ingredients are used creatively.\n\nCommon ingredients: Chicken, jackfruit seeds, onion, ginger, garlic, chili paste, turmeric, cumin, salt, oil, water, and sabarang leaves if available.\n\nPreparation style: Onion, ginger, garlic, chili, turmeric, cumin, and salt are fried first. Chicken and jackfruit seeds are added and cooked together until the flavor develops. Water is added to soften the meat and seeds.\n\nCultural value: This dish preserves seasonal cooking knowledge and the practice of reducing food waste.',
    },
    {
      'community': 'Marma',
      'title': 'Nappi with Rice',
      'category': 'Everyday Traditional Food',
      'image':
          'assets/images/cookBook/Nappi with Rice and Boiled Vegetables.png',
      'imageType': 'asset',
      'description':
          'A favorite Marma dried fish paste served with rice and boiled vegetables.',
      'full':
          'Nappi is one of the most important traditional food items of the Marma community. It is a paste made from dried fish and is commonly eaten with rice and boiled vegetables.\n\nCommon ingredients: Rice, boiled vegetables, dried fish paste or nappi, green chili, salt, onion, garlic, lemon or local sour ingredient if preferred.\n\nPreparation style: Vegetables are boiled simply. Nappi is mixed or cooked with chili, onion, garlic, and salt depending on family style. It is usually served beside hot rice and vegetables.\n\nCultural value: This dish preserves the Marma habit of simple, natural, and resourceful eating.',
    },
    {
      'community': 'Marma',
      'title': 'Bamboo Chicken',
      'category': 'Bamboo-Cooked Special Dish',
      'image': 'assets/images/cookBook/Bamboo Chicken.png',
      'imageType': 'asset',
      'description': 'A special hill dish where chicken is cooked inside bamboo.',
      'full':
          'Bamboo Chicken is a famous hill cuisine item where food is cooked inside bamboo. This technique gives the dish a special smoky and natural aroma.\n\nCommon ingredients: Chicken, bamboo tube, green chili, onion, garlic, ginger, salt, turmeric, local herbs, lemon basil or sabarang if available.\n\nPreparation style: Chicken is mixed with simple spices and herbs. The mixture is placed inside a clean bamboo tube. The bamboo is then heated over fire until the food cooks inside and absorbs the bamboo aroma.\n\nCultural value: This dish represents the connection between food, forest resources, and traditional cooking tools.',
    },
    {
      'community': 'Marma',
      'title': 'Bacchcchuri Del',
      'category': 'Bamboo Shoot Dish',
      'image': 'assets/images/cookBook/Bacchcchuri Del.png',
      'imageType': 'asset',
      'description':
          'A bamboo shoot and lentil dish cooked with simple spices and hill herbs.',
      'full':
          'Bacchcchuri Del is a bamboo shoot and lentil dish from hill cuisine. It combines boiled bamboo shoots with lentils, garlic, onion, turmeric, green chili, and wild coriander leaves.\n\nCommon ingredients: Bamboo shoots, lentils, garlic, onion, green chili, turmeric, salt, oil, wild coriander or Fuji leaves if available.\n\nPreparation style: Lentils are boiled first. Bamboo shoots are cleaned, processed, and boiled. Garlic and onion are fried with turmeric and salt, then bamboo shoots are added. Finally, the bamboo shoots are mixed with the lentils and cooked together.\n\nCultural value: This dish preserves forest food knowledge and the careful use of bamboo shoots as food.',
    },
    {
      'community': 'Marma',
      'title': 'Sabarang Ejeguri Ton',
      'category': 'Herb & Dried Shrimp Dish',
      'image': 'assets/images/cookBook/Sabarang Ejeguri Ton.png',
      'imageType': 'asset',
      'description':
          'An aromatic hill side dish made with dried shrimp and lemon basil.',
      'full':
          'Sabarang Ejeguri Ton is a flavorful hill dish made with sabarang, also known as lemon basil, and dried shrimp. It is cooked with onion, turmeric, red chili powder, oil, and salt.\n\nCommon ingredients: Dried shrimp, sabarang or lemon basil, onion, turmeric, red chili powder, oil, and salt.\n\nPreparation style: Onion is fried in oil, then dried shrimp is added and cooked with turmeric, chili powder, and salt. Sabarang leaves are added near the end so the fresh herb aroma stays strong.\n\nCultural value: This dish preserves the hill practice of using local aromatic herbs.',
    },
    {
      'community': 'Garo',
      'title': 'Nakham Bitchi',
      'category': 'Traditional Soup',
      'image': 'assets/images/cookBook/Nakham Bitchi.png',
      'imageType': 'asset',
      'description': 'A traditional Garo dried fish soup served with rice.',
      'full':
          'Nakham Bitchi is one of the most well-known traditional Garo dishes. It is a light soup made with dried fish, water, chili, and simple local ingredients.\n\nCommon ingredients: Dried fish, water, green chili, onion, garlic, salt, ginger, and local herbs if available.\n\nPreparation style: The dried fish is cleaned and boiled in water. Chili, onion, garlic, and salt are added. It is cooked until the flavor of the dried fish mixes into the soup.\n\nCultural value: Nakham Bitchi shows the Garo wisdom of preserving fish and creating strong flavor with very few ingredients.',
    },
    {
      'community': 'Garo',
      'title': 'Wak Pura',
      'category': 'Meat Dish',
      'image': 'assets/images/cookBook/Wak Pura.png',
      'imageType': 'asset',
      'description':
          'A Garo smoked pork dish cooked with chili, ginger, garlic, and local herbs.',
      'full':
          'Wak Pura is a traditional Garo pork dish. Smoked pork is strongly connected with Garo cooking style. This dish is usually prepared with pork, chili, ginger, garlic, and local herbs.\n\nCommon ingredients: Pork, ginger, garlic, green chili, salt, onion, local herbs, bamboo shoot or leafy vegetables if preferred.\n\nPreparation style: The pork is cleaned and cooked slowly with ginger, garlic, chili, and salt. In some versions, the pork is smoked first, then cooked with herbs.\n\nCultural value: Wak Pura preserves the Garo tradition of meat preparation, smoking, and family-style cooking.',
    },
    {
      'community': 'Garo',
      'title': 'Bamboo Shoot Curry',
      'category': 'Bamboo Shoot Dish',
      'image': 'assets/images/cookBook/Bamboo Shoot Curry.png',
      'imageType': 'asset',
      'description':
          'A Garo bamboo shoot curry cooked with simple spices and local herbs.',
      'full':
          'Bamboo shoot is a popular ingredient in Garo food culture. This dish represents forest food wisdom. Bamboo shoots are collected, cleaned, sliced, and cooked with dried fish, pork, or simple vegetables.\n\nCommon ingredients: Bamboo shoots, dried fish or pork, green chili, garlic, onion, salt, turmeric, and local herbs.\n\nPreparation style: Bamboo shoots are sliced and boiled first. Then they are cooked with chili, garlic, onion, salt, and dried fish or pork.\n\nCultural value: This dish preserves the Garo connection with forest resources and seasonal food.',
    },
    {
      'community': 'Garo',
      'title': 'Minil Songa',
      'category': 'Rice Dish / Festival Food',
      'image': 'assets/images/cookBook/Minil Songa.png',
      'imageType': 'asset',
      'description': 'A traditional Garo sticky rice dish cooked inside bamboo.',
      'full':
          'Minil Songa is a traditional Garo sticky rice dish cooked inside bamboo. It is made with sticky rice and cooked slowly in bamboo over fire.\n\nCommon ingredients: Sticky rice, bamboo tube, water, banana leaf or clean leaf for sealing, salt if preferred.\n\nPreparation style: Sticky rice is washed and soaked. It is placed inside a clean bamboo tube with water. The bamboo opening is sealed with leaf, then cooked over fire until the rice becomes soft and aromatic.\n\nCultural value: Minil Songa preserves Garo bamboo cooking knowledge and the cultural importance of rice.',
    },
  ];

  @override
  void initState() {
    super.initState();
    fetchApprovedDishes();
  }

  Future<void> fetchApprovedDishes() async {
    try {
      setState(() {
        loadingApprovedDishes = true;
      });

      final data = await supabase
          .from('vault_submissions')
          .select()
          .eq('content_type', 'ethnic_cookbook')
          .eq('status', 'approved')
          .order('created_at', ascending: false);

      final fetchedDishes = List<Map<String, dynamic>>.from(data).map((item) {
        final ingredients = item['ingredients']?.toString().trim() ?? '';
        final preparation = item['preparation']?.toString().trim() ?? '';
        final culturalValue = item['cultural_value']?.toString().trim() ?? '';
        final fullContent = item['full_content']?.toString().trim() ?? '';

        String full = fullContent;

        if (full.isEmpty) {
          full =
              'Common ingredients: $ingredients\n\nPreparation style: $preparation\n\nCultural value: $culturalValue';
        }

        return {
          'community': item['community']?.toString() ?? '',
          'title': item['title']?.toString() ?? '',
          'category': item['category']?.toString() ?? '',
          'description': item['description']?.toString() ?? '',
          'full': full,
          'image': item['image_url']?.toString() ?? '',
          'imageType': 'network',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        approvedDishes = fetchedDishes;
        loadingApprovedDishes = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingApprovedDishes = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load approved dishes: $e'),
        ),
      );
    }
  }

  List<Map<String, String>> get allDishes {
    return [
      ...dishes,
      ...approvedDishes,
    ];
  }

  List<Map<String, String>> get filteredDishes {
    return allDishes
        .where((item) => item['community'] == selectedCommunity)
        .toList();
  }

  Widget headerSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 34, 26, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ethnic Cookbook',
                  style: TextStyle(
                    color: orange,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Traditional dishes and food heritage',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 14.5,
                    height: 1.25,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: fetchApprovedDishes,
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: loadingApprovedDishes
                  ? Padding(
                      padding: const EdgeInsets.all(11),
                      child: CircularProgressIndicator(
                        color: orange,
                        strokeWidth: 2.4,
                      ),
                    )
                  : Icon(
                      Icons.refresh_rounded,
                      color: orange,
                      size: 24,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget communityTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
      child: Row(
        children: [
          communityButton('Chakma'),
          const SizedBox(width: 12),
          communityButton('Marma'),
          const SizedBox(width: 12),
          communityButton('Garo'),
        ],
      ),
    );
  }

  Widget communityButton(String community) {
    final bool selected = selectedCommunity == community;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedCommunity = community;
          });
        },
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? orange : const Color(0xFFF6F1EA),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            community,
            style: TextStyle(
              color: selected ? Colors.white : textDark,
              fontSize: 15,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget dishImage(Map<String, String> item) {
    final image = item['image'] ?? '';
    final imageType = item['imageType'] ?? 'asset';

    if (image.isEmpty) {
      return Container(
        height: 104,
        width: 104,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4E6),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Icon(
          Icons.image_not_supported_outlined,
          color: orange,
          size: 32,
        ),
      );
    }

    if (imageType == 'network') {
      return Image.network(
        image,
        height: 104,
        width: 104,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 104,
            width: 104,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E6),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              Icons.broken_image_outlined,
              color: orange,
              size: 32,
            ),
          );
        },
      );
    }

    return Image.asset(
      image,
      height: 104,
      width: 104,
      fit: BoxFit.cover,
      cacheWidth: 320,
      cacheHeight: 320,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 104,
          width: 104,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4E6),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Icon(
            Icons.image_not_supported_outlined,
            color: orange,
            size: 32,
          ),
        );
      },
    );
  }

  Widget dishCard(Map<String, String> item) {
    return GestureDetector(
      onTap: () => showDishDetails(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: dishImage(item),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        height: 1.17,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${item['category']} • ${item['community']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: orange,
                        fontSize: 11.7,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item['description'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textGrey,
                        fontSize: 12.2,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                      ),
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

  Widget dishList() {
    final data = filteredDishes;

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 26, 26, 112),
      child: Column(
        children: [
          if (loadingApprovedDishes)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: LinearProgressIndicator(
                color: orange,
                backgroundColor: const Color(0xFFFFF4E6),
              ),
            ),
          if (data.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                'No cookbook content found.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textGrey,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            for (final item in data) dishCard(item),
        ],
      ),
    );
  }

  Widget paragraphText(String text) {
    final paragraphs = text.split('\n\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < paragraphs.length; i++) ...[
          Text(
            paragraphs[i].trim(),
            textAlign: TextAlign.justify,
            style: TextStyle(
              color: textDark,
              fontSize: 14.7,
              height: 1.58,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (i != paragraphs.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }

  void showDishDetails(Map<String, String> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.42,
          maxChildSize: 0.92,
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
                      item['title'] ?? '',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4E6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${item['category']} • ${item['community']}',
                        style: TextStyle(
                          color: orange,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    paragraphText(item['full'] ?? ''),
                  ],
                ),
              ),
            );
          },
        );
      },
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
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const VaultPage()),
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
                color: active ? orange : textGrey,
                size: 25,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: active ? orange : textGrey,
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
            bottomNavItem(index: 0, icon: Icons.home_outlined, label: 'Home'),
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
                RefreshIndicator(
                  color: orange,
                  onRefresh: fetchApprovedDishes,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        headerSection(),
                        communityTabs(),
                        dishList(),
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