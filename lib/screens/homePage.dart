import 'dart:math';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'vaultPage.dart';
import 'marketplacePage.dart';
import 'communityPage.dart';
import 'stayHostingPage.dart';
import 'profilePage.dart';
import 'culturalArchivePage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);
  final Color orange = const Color(0xFFD97706);
  final Color purple = const Color(0xFF44104A);

  final SupabaseClient supabase = Supabase.instance.client;

  bool loading = true;
  bool productsLoading = true;
  bool postsLoading = true;

  String userName = 'User';
  String? avatarUrl;

  List<Map<String, dynamic>> featuredProducts = [];
  List<Map<String, dynamic>> latestPosts = [];
  Map<String, Map<String, dynamic>> postUserProfiles = {};

  late Map<String, String> selectedArchive;

  final List<Map<String, String>> culturalArchives = [
    {
      'community': 'Chakma',
      'title': 'Biju Festival',
      'description':
          'A joyful new year celebration connected with flowers, water, food and community bonding.',
    },
    {
      'community': 'Marma',
      'title': 'Sangrai Festival',
      'description':
          'A traditional water festival that represents renewal, respect and cultural happiness.',
    },
    {
      'community': 'Garo',
      'title': 'Wangala Festival',
      'description':
          'A harvest thanksgiving festival celebrated with drums, dance and gratitude.',
    },
    {
      'community': 'Chakma',
      'title': 'Traditional Weaving',
      'description':
          'Handmade textile patterns that preserve memory, identity and ethnic beauty.',
    },
    {
      'community': 'Marma',
      'title': 'Bamboo Dance',
      'description':
          'A cultural performance showing rhythm, teamwork and traditional celebration.',
    },
    {
      'community': 'Garo',
      'title': 'Dama Drum',
      'description':
          'A traditional drum used in festivals, dances and community gatherings.',
    },
  ];

  @override
  void initState() {
    super.initState();
    randomizeArchive();
    loadHomeData();
  }

  void randomizeArchive() {
    selectedArchive =
        culturalArchives[Random().nextInt(culturalArchives.length)];
  }

  Future<void> loadHomeData() async {
    await Future.wait([
      loadUserProfile(),
      fetchFeaturedProducts(),
      fetchLatestPosts(),
    ]);

    if (!mounted) return;

    setState(() {
      loading = false;
    });
  }

  Future<void> refreshHome() async {
    setState(() {
      loading = true;
      productsLoading = true;
      postsLoading = true;
      randomizeArchive();
    });

    await loadHomeData();
  }

  Future<void> loadUserProfile() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) return;

      final data = await supabase
          .from('profiles')
          .select('name, avatar_url')
          .eq('id', user.id)
          .single();

      if (!mounted) return;

      setState(() {
        userName = safeText(data['name'], 'User');
        avatarUrl = data['avatar_url']?.toString();
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        userName = 'User';
        avatarUrl = null;
      });
    }
  }

  Future<void> fetchFeaturedProducts() async {
    try {
      final data = await supabase
          .from('products')
          .select('id, name, price, image_url, status, created_at')
          .eq('status', 'approved')
          .order('created_at', ascending: false)
          .limit(2);

      if (!mounted) return;

      setState(() {
        featuredProducts = List<Map<String, dynamic>>.from(data);
        productsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        featuredProducts = [];
        productsLoading = false;
      });
    }
  }

  Future<void> fetchLatestPosts() async {
    try {
      final data = await supabase
          .from('community_posts')
          .select('id, user_id, community, content, created_at')
          .order('created_at', ascending: false)
          .limit(1);

      final postList = List<Map<String, dynamic>>.from(data);

      final userIds = postList
          .map((item) => item['user_id']?.toString())
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toSet()
          .toList();

      final Map<String, Map<String, dynamic>> profileMap = {};

      if (userIds.isNotEmpty) {
        final profileData = await supabase
            .from('profiles')
            .select('id, name, avatar_url')
            .inFilter('id', userIds);

        for (final profile in List<Map<String, dynamic>>.from(profileData)) {
          profileMap[profile['id'].toString()] = profile;
        }
      }

      if (!mounted) return;

      setState(() {
        latestPosts = postList;
        postUserProfiles = profileMap;
        postsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        latestPosts = [];
        postUserProfiles = {};
        postsLoading = false;
      });
    }
  }

  String safeText(dynamic value, String fallback) {
    final text = value?.toString().trim();

    if (text == null || text.isEmpty) {
      return fallback;
    }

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

  String postUserName(Map<String, dynamic> post) {
    final userId = post['user_id']?.toString();

    if (userId == null) {
      return 'Unknown User';
    }

    return postUserProfiles[userId]?['name']?.toString() ?? 'Unknown User';
  }

  String postUserAvatar(Map<String, dynamic> post) {
    final userId = post['user_id']?.toString();

    if (userId == null) {
      return '';
    }

    return postUserProfiles[userId]?['avatar_url']?.toString() ?? '';
  }

  Widget userAvatar() {
    final url = avatarUrl?.trim() ?? '';

    if (url.isEmpty) {
      return CircleAvatar(
        radius: 25,
        backgroundColor: const Color(0xFFEFF4EA),
        child: Icon(
          Icons.person,
          color: darkGreen,
          size: 27,
        ),
      );
    }

    return CircleAvatar(
      radius: 25,
      backgroundColor: const Color(0xFFEFF4EA),
      backgroundImage: NetworkImage(url),
      onBackgroundImageError: (_, __) {},
    );
  }

  Widget postAvatar(Map<String, dynamic> post) {
    final url = postUserAvatar(post).trim();

    if (url.isEmpty) {
      return CircleAvatar(
        radius: 21,
        backgroundColor: const Color(0xFFEFF4EA),
        child: Icon(
          Icons.person,
          color: darkGreen,
          size: 22,
        ),
      );
    }

    return CircleAvatar(
      radius: 21,
      backgroundColor: const Color(0xFFEFF4EA),
      backgroundImage: NetworkImage(url),
      onBackgroundImageError: (_, __) {},
    );
  }

  Widget topSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 34, 26, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
            child: userAvatar(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $userName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Explore Bangladesh’s ethnic heritage',
                  maxLines: 2,
                  style: TextStyle(
                    color: textDark,
                    fontSize: 14.2,
                    height: 1.25,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget culturalArchiveSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
      child: GestureDetector(
        onTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const CulturalArchivePage()),
          );
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 17, 14, 17),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF4EA),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: darkGreen.withOpacity(0.13),
            ),
            boxShadow: [
              BoxShadow(
                color: darkGreen.withOpacity(0.06),
                blurRadius: 14,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CULTURAL ARCHIVE',
                      style: TextStyle(
                        color: darkGreen.withOpacity(0.75),
                        fontSize: 11.5,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      selectedArchive['title'] ?? 'Explore Heritage',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textDark,
                        fontSize: 21,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      selectedArchive['community'] ?? '',
                      style: TextStyle(
                        color: orange,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      selectedArchive['description'] ?? '',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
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
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () {
                  setState(() {
                    randomizeArchive();
                  });
                },
                child: Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: darkGreen.withOpacity(0.12),
                    ),
                  ),
                  child: Icon(
                    Icons.shuffle_rounded,
                    color: darkGreen,
                    size: 19,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 26, 26, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            color: textDark,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget productPreviewCard(Map<String, dynamic> product) {
    final imageUrl = product['image_url']?.toString().trim();

    return Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MarketplacePage()),
          );
        },
        child: Container(
          height: 172,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(18)),
                child: imageUrl == null || imageUrl.isEmpty
                    ? Container(
                        height: 92,
                        width: double.infinity,
                        color: const Color(0xFFEFF4EA),
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: darkGreen,
                        ),
                      )
                    : Image.network(
                        imageUrl,
                        height: 92,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Container(
                            height: 92,
                            width: double.infinity,
                            color: const Color(0xFFEFF4EA),
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: darkGreen,
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 0),
                child: Text(
                  product['name']?.toString() ?? 'No Name',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textDark,
                    fontSize: 12.8,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 0, 11, 12),
                child: Text(
                  '৳ ${formatPrice(product['price'])}',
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
      ),
    );
  }

  Widget featuredProductsSection() {
    return Column(
      children: [
        sectionTitle('Featured Products'),
        const SizedBox(height: 13),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: productsLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: darkGreen,
                  ),
                )
              : featuredProducts.isEmpty
                  ? emptyBox('No approved products yet.')
                  : Row(
                      children: [
                        productPreviewCard(featuredProducts[0]),
                        const SizedBox(width: 14),
                        if (featuredProducts.length > 1)
                          productPreviewCard(featuredProducts[1])
                        else
                          const Expanded(child: SizedBox()),
                      ],
                    ),
        ),
      ],
    );
  }

  Widget staySection() {
    return Column(
      children: [
        sectionTitle('Stay Experience'),
        const SizedBox(height: 13),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StayHostingPage()),
              );
            },
            child: Container(
              height: 128,
              width: double.infinity,
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E3),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFFFE2C2)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -6,
                    bottom: -8,
                    child: Icon(
                      Icons.home_work_rounded,
                      color: orange.withOpacity(0.17),
                      size: 86,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stay with Ethnic Communities',
                        maxLines: 2,
                        style: TextStyle(
                          color: purple,
                          fontSize: 19,
                          height: 1.08,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Explore one local hosting experience.',
                        maxLines: 2,
                        style: TextStyle(
                          color: textDark,
                          fontSize: 12.5,
                          height: 1.3,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        height: 30,
                        width: 103,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: purple,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Text(
                          'Explore Stay',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget latestPostCard(Map<String, dynamic> post) {
    final content = safeText(post['content'], 'No content');

    return GestureDetector(
      onTap: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const CommunityPage()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            postAvatar(post),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    postUserName(post),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textDark,
                      fontSize: 13.8,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    safeText(post['community'], 'Community'),
                    style: TextStyle(
                      color: darkGreen,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: textGrey.withOpacity(0.75),
              size: 15,
            ),
          ],
        ),
      ),
    );
  }

  Widget latestCommunityPostSection() {
    return Column(
      children: [
        sectionTitle('Latest Community Post'),
        const SizedBox(height: 13),
        Padding(
          padding: const EdgeInsets.fromLTRB(26, 0, 26, 120),
          child: postsLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: darkGreen,
                  ),
                )
              : latestPosts.isEmpty
                  ? emptyBox('No community posts yet.')
                  : latestPostCard(latestPosts.first),
        ),
      ],
    );
  }

  Widget emptyBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: textGrey,
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget bottomNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isSelected = selectedIndex == index;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (index == 1) {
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
          } else {
            setState(() {
              selectedIndex = index;
            });
          }
        },
        child: SizedBox(
          height: 62,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 25,
                color: isSelected ? darkGreen : textGrey,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  color: isSelected ? darkGreen : textGrey,
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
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
              icon: Icons.home_rounded,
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
              icon: Icons.person_outline_rounded,
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget bodyContent() {
    if (loading) {
      return Center(
        child: CircularProgressIndicator(
          color: darkGreen,
        ),
      );
    }

    return RefreshIndicator(
      color: darkGreen,
      onRefresh: refreshHome,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            topSection(),
            culturalArchiveSection(),
            featuredProductsSection(),
            staySection(),
            latestCommunityPostSection(),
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
                bodyContent(),
                bottomNavigation(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}