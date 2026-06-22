import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'homePage.dart';
import 'vaultPage.dart';
import 'marketplacePage.dart';
import 'communityPage.dart';
import 'profilePage.dart';

class LivingWisdomPage extends StatefulWidget {
  const LivingWisdomPage({super.key});

  @override
  State<LivingWisdomPage> createState() => _LivingWisdomPageState();
}

class _LivingWisdomPageState extends State<LivingWisdomPage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);

  final SupabaseClient supabase = Supabase.instance.client;

  String selectedCommunity = 'Chakma';

  bool loadingApprovedItems = false;
  List<Map<String, String>> approvedWisdomItems = [];

  final List<Map<String, String>> wisdomItems = [
    {
      'community': 'Chakma',
      'title': 'Jhum Cultivation',
      'category': 'Agriculture & Nature Knowledge',
      'image': 'assets/images/livingWisdom/Jhum Cultivation (1).png',
      'imageType': 'asset',
      'description':
          'Traditional hill farming wisdom connected with soil, rain, seasons, seeds, forests, and family cooperation.',
      'full':
          'Jhum cultivation is one of the most important traditional livelihood practices of the Chakma people. It is a form of shifting hill cultivation where families grow crops on hill slopes by following seasonal cycles. Traditionally, Chakma people cultivated paddy, maize, cotton, sesame, vegetables, and spices in their jhum fields.\n\nThis practice is not only about farming; it carries deep knowledge about soil, rain, forest, seeds, seasons, and hill ecology. In Chakma society, jhum is connected with family cooperation. Men and women both take part in preparing the field, sowing seeds, removing weeds, harvesting crops, and carrying food home.\n\nThis wisdom teaches that farming should follow the rhythm of nature. Older Chakma farmers understand when the rain may come, which slope is suitable for which crop, and how different crops can grow together in one field.\n\nPreservation note: This wisdom can be preserved through elder interviews, photos of traditional tools, seasonal farming calendars, seed names, crop names, and stories of how families worked together in jhum fields.',
    },
    {
      'community': 'Chakma',
      'title': 'Forest and Plant Knowledge',
      'category': 'Traditional Medicine & Environmental Knowledge',
      'image': 'assets/images/livingWisdom/Forest and Plant Knowledge  3.png',
      'imageType': 'asset',
      'description':
          'Knowledge of forest plants used for food, healing, daily survival, and respect for nature.',
      'full':
          'The Chakma community has long used forest plants for food, healing, and daily survival. Traditional healers and elders know which plants are useful for common health problems, which leaves or roots should be collected, and how they should be prepared.\n\nThis living wisdom is not only about treating sickness. It also teaches respect for the forest. Plants are not seen only as resources; they are part of the living environment that supports the community.\n\nThe Chakma also use wild vegetables and non-cultivated plants in daily diets. This knowledge is passed from older generations to younger people through observation, practice, and oral teaching.\n\nPreservation note: This content should be handled carefully. The app should preserve plant names, cultural uses, food uses, and elder memories, but avoid giving direct medical instructions.',
    },
    {
      'community': 'Chakma',
      'title': 'Bamboo and Handmade Craft',
      'category': 'Craft, Housing & Daily Life',
      'image': 'assets/images/livingWisdom/Bamboo and Handmade Craft 1.png',
      'imageType': 'asset',
      'description':
          'Bamboo-based knowledge used in houses, baskets, tools, cooking items, storage, and craft products.',
      'full':
          'Bamboo is one of the most important natural materials in Chakma daily life. For generations, Chakma families have used bamboo for houses, baskets, household tools, cooking items, fences, storage, and craft products.\n\nThis wisdom shows how people can live with locally available natural materials. Bamboo is light, flexible, strong, and grows in the hill environment. Chakma elders and craft makers know how to cut bamboo, split it, dry it, shape it, and weave it into useful objects.\n\nBamboo wisdom also appears in food culture. Bamboo shoots are a traditional Chakma food, and some traditional foods are cooked inside bamboo over a low fire.\n\nPreservation note: The app can preserve this wisdom through photos of bamboo tools, artisan profiles, short craft videos, names of traditional bamboo items, and stories from elderly craft makers.',
    },
    {
      'community': 'Chakma',
      'title': 'Oral Storytelling',
      'category': 'Oral Tradition & Community Knowledge',
      'image': 'assets/images/livingWisdom/Oral Storytelling 1.png',
      'imageType': 'asset',
      'description':
          'Elder wisdom, folktales, memories, songs, proverbs, and moral lessons passed through stories.',
      'full':
          'Oral storytelling is an important way of preserving Chakma culture. Before written records became common, many values, memories, folk beliefs, life lessons, and historical experiences were passed through spoken stories.\n\nElders taught children through folktales, family memories, songs, proverbs, and explanations of festivals or customs. Storytelling is not just entertainment; it is a cultural classroom.\n\nThrough stories, children learn respect for elders, kindness, honesty, courage, family responsibility, and respect for nature. If elder stories are not recorded, many parts of cultural memory may disappear.\n\nPreservation note: The app can preserve oral wisdom through audio recordings, short text stories, elder interview videos, and community-approved folktales.',
    },
    {
      'community': 'Marma',
      'title': 'Yea / Jhum Cultivation',
      'category': 'Agriculture & Nature Knowledge',
      'image': 'assets/images/livingWisdom/jhum 1.png',
      'imageType': 'asset',
      'description':
          'Marma hill farming wisdom connected with seasonal rain, forest knowledge, family labor, and food security.',
      'full':
          'Jhum cultivation is one of the most important traditional livelihood practices of the Marma community. Among Marmas it is also called Yea. This farming system is deeply connected with hill life, seasonal rain, forest knowledge, family labor, and food security.\n\nThe work usually includes selecting land, clearing the field, waiting for early rain, sowing seeds, removing weeds, and harvesting crops. Traditional knowledge is very important because farmers must understand hill slope, soil strength, rainfall timing, and crop combinations.\n\nFor the Marma people, jhum is not only an economic activity. It is also part of identity and family life. Children learn by watching their parents and grandparents.\n\nPreservation note: Preserve this wisdom through elder interviews, photos of hill fields, crop names, seasonal farming calendars, traditional tools, and short stories from Marma farmers.',
    },
    {
      'community': 'Marma',
      'title': 'Forest Food and Herbal Knowledge',
      'category': 'Forest Knowledge & Traditional Health',
      'image': 'assets/images/livingWisdom/Forest Food and Herbal Knowledge.png',
      'imageType': 'asset',
      'description':
          'Forest-based knowledge about vegetables, roots, tubers, plants, food, health, and survival.',
      'full':
          'The Marma community has long depended on the hill forest for food, daily materials, and traditional health knowledge. Their relationship with the forest is not only practical but also cultural.\n\nElders know which plants are edible, which should be avoided, when certain forest foods are available, and how they should be prepared. Some plants may be used as food, some as household materials, and some in traditional healing practices.\n\nForest food knowledge is very important because it supports survival during difficult times. It also helps people understand the seasons, because certain leaves, fruits, shoots, or roots appear at specific times of the year.\n\nPreservation note: Include plant names, food uses, seasonal availability, photos of forest vegetables, and elder memories. Avoid direct medical instructions.',
    },
    {
      'community': 'Marma',
      'title': 'Weaving and Household Craft',
      'category': 'Craft, Clothing & Daily Life',
      'image':
          'assets/images/livingWisdom/Weaving, Bamboo, and Household Craft Wisdom.png',
      'imageType': 'asset',
      'description':
          'Handmade skills connected with weaving, bamboo, clothing, household items, and cultural identity.',
      'full':
          'Traditional craft is an important part of Marma living wisdom. Marma women are especially known for weaving. Traditional clothing and household production were once closely connected with daily life, not just with the market.\n\nMarma dress also carries cultural identity. Traditional weaving is not only about making cloth; it is a skill passed through generations. It includes choosing thread, preparing patterns, understanding color combinations, and weaving fabric with patience and accuracy.\n\nBesides weaving, bamboo and wood are also important materials in Marma household life. Bamboo baskets, household tools, woven cloth, and handmade items show how skill, nature, and daily life come together.\n\nPreservation note: Collect photos of woven cloth, bamboo baskets, traditional dress, craft tools, and artisan interviews.',
    },
    {
      'community': 'Marma',
      'title': 'Buddhist Moral Wisdom',
      'category': 'Spiritual & Community Wisdom',
      'image': 'assets/images/livingWisdom/Buddhist Moral Wisdom.png',
      'imageType': 'asset',
      'description':
          'Spiritual and moral values connected with kindness, calmness, respect, generosity, and Sangrai.',
      'full':
          'Most Marma people follow Theravada Buddhism, and Buddhist values strongly influence their lifestyle, festivals, rituals, and community behavior.\n\nOne of the most important Marma festivals is Sangrai, the Marma New Year festival. It is celebrated with joy, social gathering, water-related rituals, respect for elders, and community bonding.\n\nBuddhist moral wisdom in Marma life teaches values such as kindness, calm behavior, respect for elders, generosity, self-control, and peaceful living. Elders play an important role in explaining why people should live with honesty, patience, and respect.\n\nPreservation note: Preserve this through Sangrai stories, elder interviews, festival photos, temple-related cultural explanations, moral sayings, and short audio clips.',
    },
    {
      'community': 'Garo',
      'title': 'Wangala Festival Wisdom',
      'category': 'Festival, Agriculture & Spiritual Wisdom',
      'image': 'assets/images/livingWisdom/Wangala Festival (2).png',
      'imageType': 'asset',
      'description':
          'Harvest thanksgiving wisdom that teaches gratitude, respect for food, nature, farmers, and community unity.',
      'full':
          'Wangala is one of the most important traditional festivals of the Garo community. It is widely known as the harvest thanksgiving festival. It is a time when the community expresses thankfulness for crops, nature, and the blessings of the year.\n\nThis living wisdom teaches that food is not only an economic product; it is connected with nature, labor, family, and community life. Through Wangala, younger generations learn that land, crops, and nature should be respected.\n\nWangala is also known for music, dance, traditional dress, drums, and community gathering. These performances carry cultural memory, rhythm, identity, and collective happiness.\n\nPreservation note: Preserve Wangala through festival photos, elder interviews, drum sounds, dance videos, traditional dress details, and explanations of harvest rituals.',
    },
    {
      'community': 'Garo',
      'title': 'Matrilineal Family Wisdom',
      'category': 'Family, Social Structure & Community Wisdom',
      'image': 'assets/images/livingWisdom/Matrilineal Family Wisdom.png',
      'imageType': 'asset',
      'description':
          'Garo family wisdom where identity and inheritance are strongly connected with the mother’s line.',
      'full':
          'One of the most unique living wisdoms of the Garo community is their matrilineal family system. In Garo society, children traditionally take their clan identity from the mother’s line, and daughters inherit family property.\n\nThis system shows a different way of organizing family and inheritance. It does not simply mean women control everything; rather, family continuity, clan identity, and inheritance are deeply connected with women.\n\nThe selected daughter is often known as Nakna. She carries special responsibility for family property and continuity. This wisdom teaches responsibility, care for family, and respect for women’s role in society.\n\nPreservation note: Preserve this through family stories, elder explanations, diagrams of mother-line inheritance, glossary words such as Nakna, and interviews about changing family customs.',
    },
    {
      'community': 'Garo',
      'title': 'Jhum and Forest-Based Livelihood',
      'category': 'Agriculture, Forest & Survival Knowledge',
      'image': 'assets/images/livingWisdom/Jhum and Forest-Based.png',
      'imageType': 'asset',
      'description':
          'Traditional survival knowledge connected with agriculture, forest resources, seasons, and respect for nature.',
      'full':
          'Like many hill and forest-based communities, the Garo people have traditionally depended on agriculture and forest resources. Their traditional economic life is connected with subsistence agriculture, jhum cultivation, and forest-based livelihood practices.\n\nThis wisdom is about knowing how to live with land, seasons, and natural resources. Traditional farmers understand when to prepare land, when to plant, how to read rainfall, and how to use natural materials carefully.\n\nForest-based livelihood knowledge is also important. Garo communities living near forest areas often have knowledge of useful plants, seasonal foods, bamboo, fuel, leaves, and other natural resources.\n\nPreservation note: Preserve this through seasonal farming calendars, crop names, elder interviews, photos of fields and forests, traditional tools, and stories of forest-based life.',
    },
    {
      'community': 'Garo',
      'title': 'Nokpante and Youth Learning',
      'category': 'Education, Youth Training & Oral Tradition',
      'image':
          'assets/images/livingWisdom/Nokpante and Youth Learning Wisdom.png',
      'imageType': 'asset',
      'description':
          'Traditional youth learning wisdom connected with discipline, community duty, elder guidance, and oral teaching.',
      'full':
          'A traditional part of Garo society was the Nokpante, often described as a village bachelor dormitory or youth house. In older Garo tradition, unmarried young men stayed or trained there and learned discipline, social responsibility, community duties, skills, and cultural values.\n\nNokpante was more than a sleeping place. It worked like a traditional learning center where young people learned from elders and from one another. They learned how to behave in society, how to protect and serve the village, and how to participate in community events.\n\nThis wisdom shows that the Garo community had its own system of youth development. Education was not limited to books. Young people learned through practice, observation, storytelling, discipline, music, work, and community service.\n\nPreservation note: Preserve this by recording elder memories about Nokpante, explaining its role in simple language, and connecting it with elder-youth knowledge sharing.',
    },
  ];

  @override
  void initState() {
    super.initState();
    fetchApprovedWisdomItems();
  }

  Future<void> fetchApprovedWisdomItems() async {
    try {
      setState(() {
        loadingApprovedItems = true;
      });

      final data = await supabase
          .from('vault_submissions')
          .select()
          .eq('content_type', 'living_wisdom')
          .eq('status', 'approved')
          .order('created_at', ascending: false);

      final fetchedItems = List<Map<String, dynamic>>.from(data).map((item) {
        return {
          'community': item['community']?.toString() ?? '',
          'title': item['title']?.toString() ?? '',
          'category': item['category']?.toString() ?? '',
          'description': item['description']?.toString() ?? '',
          'full': item['full_content']?.toString() ?? '',
          'image': item['image_url']?.toString() ?? '',
          'imageType': 'network',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        approvedWisdomItems = fetchedItems;
        loadingApprovedItems = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingApprovedItems = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load approved wisdom: $e'),
        ),
      );
    }
  }

  List<Map<String, String>> get allWisdomItems {
    return [
      ...wisdomItems,
      ...approvedWisdomItems,
    ];
  }

  List<Map<String, String>> get filteredItems {
    return allWisdomItems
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
                  'Living Wisdom',
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Stories, knowledge and values from elders',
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
            onTap: fetchApprovedWisdomItems,
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4EA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: loadingApprovedItems
                  ? Padding(
                      padding: const EdgeInsets.all(11),
                      child: CircularProgressIndicator(
                        color: darkGreen,
                        strokeWidth: 2.4,
                      ),
                    )
                  : Icon(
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
            color: selected ? darkGreen : const Color(0xFFF1F2F0),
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

  Widget wisdomImage(Map<String, String> item) {
    final image = item['image'] ?? '';
    final imageType = item['imageType'] ?? 'asset';

    if (image.isEmpty) {
      return Container(
        height: 104,
        width: 104,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4EA),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Icon(
          Icons.image_not_supported_outlined,
          color: darkGreen,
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
              color: const Color(0xFFEFF4EA),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              Icons.broken_image_outlined,
              color: darkGreen,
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
            color: const Color(0xFFEFF4EA),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Icon(
            Icons.image_not_supported_outlined,
            color: darkGreen,
            size: 32,
          ),
        );
      },
    );
  }

  Widget wisdomCard(Map<String, String> item) {
    return GestureDetector(
      onTap: () => showWisdomDetails(item),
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
              child: wisdomImage(item),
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
                        color: darkGreen,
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

  Widget wisdomList() {
    final data = filteredItems;

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 26, 26, 112),
      child: Column(
        children: [
          if (loadingApprovedItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: LinearProgressIndicator(
                color: darkGreen,
                backgroundColor: const Color(0xFFEFF4EA),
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
                'No living wisdom content found.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textGrey,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            for (final item in data) wisdomCard(item),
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

  void showWisdomDetails(Map<String, String> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.74,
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
                        color: const Color(0xFFEFF4EA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${item['category']} • ${item['community']}',
                        style: TextStyle(
                          color: darkGreen,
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
                color: active ? darkGreen : textGrey,
                size: 25,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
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
                RefreshIndicator(
                  color: darkGreen,
                  onRefresh: fetchApprovedWisdomItems,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        headerSection(),
                        communityTabs(),
                        wisdomList(),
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