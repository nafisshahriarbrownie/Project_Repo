import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'homePage.dart';
import 'vaultPage.dart';
import 'marketplacePage.dart';
import 'communityPage.dart';
import 'profilePage.dart';

class CulturalArchivePage extends StatefulWidget {
  const CulturalArchivePage({super.key});

  @override
  State<CulturalArchivePage> createState() => _CulturalArchivePageState();
}

class _CulturalArchivePageState extends State<CulturalArchivePage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color orange = const Color(0xFFD97706);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);

  final SupabaseClient supabase = Supabase.instance.client;

  String selectedCommunity = 'Chakma';

  bool loadingApprovedItems = false;
  List<Map<String, String>> approvedArchiveItems = [];

  final List<Map<String, String>> archiveItems = [
    {
      'community': 'Chakma',
      'title': 'Biju / Bizu Festival',
      'category': 'Festival & Ritual',
      'image': 'assets/images/culturalArchive/chakma_biju.png',
      'description':
          'Biju is the main New Year festival of the Chakma people, celebrated with flowers, prayers, traditional food, family visits, dance, and respect for nature.',
      'full':
          'Biju, also known as Bizu, is the most important traditional festival of the Chakma community. It is celebrated as the Chakma New Year festival and usually continues for three days. The festival represents new beginning, peace, family bonding, respect for nature, and community unity.\n\nThe first day is known as Phool Biju. On this day, people wake up early, clean their houses, collect flowers, and decorate their homes. Flowers are also floated in rivers, streams, or ponds as a symbol of purity, peace, and renewal. Many people visit Buddhist temples, light candles, and pray for happiness and wellbeing.\n\nThe second day is called Mul Biju. This is the main celebration day. People wear traditional clothes, visit relatives and neighbours, exchange greetings, and enjoy traditional food. A special mixed vegetable dish called Pajon is often prepared during this time. Families and communities gather together, and cultural programs, songs, and dances are performed.\n\nThe final day is connected with rest, blessings, religious practice, and respect for elders. People seek forgiveness, show love to family members, and maintain social harmony. Biju is not only a festival; it is a complete expression of Chakma cultural identity.',
    },
    {
      'community': 'Chakma',
      'title': 'Chakma Traditional Dress: Pinon-Hadi',
      'category': 'Traditional Dress & Textile',
      'image': 'assets/images/culturalArchive/chakma_dress.png',
      'description':
          'Pinon-Hadi is the traditional dress of Chakma women, known for handwoven patterns, colourful designs, and strong cultural identity.',
      'full':
          'The traditional dress of Chakma women is known as Pinon-Hadi. It is one of the most visible symbols of Chakma cultural identity. The Pinon is worn around the waist as the lower garment, while the Hadi is worn over the upper body. These clothes are usually colourful, elegant, and decorated with handwoven patterns.\n\nPinon-Hadi is traditionally made through weaving. Chakma women have long been skilled in producing beautiful textile designs using looms. The patterns and colours often carry cultural meaning and show the artistic knowledge of the community. During festivals such as Biju, women wear Pinon-Hadi with ornaments and jewellery, making the dress an important part of celebration and cultural performance.\n\nThis traditional dress is not only clothing. It represents women’s craftsmanship, community identity, beauty, and heritage. It also connects the younger generation with the history and lifestyle of the Chakma people.',
    },
    {
      'community': 'Chakma',
      'title': 'Bizu Dance',
      'category': 'Music & Dance',
      'image': 'assets/images/culturalArchive/chakma_bizu_dance.png',
      'description':
          'Bizu Dance is a traditional Chakma group dance performed during Biju festival, showing joy, rhythm, unity, and cultural pride.',
      'full':
          'Bizu Dance is a traditional Chakma dance performed during the Biju New Year festival. It is one of the most beautiful cultural performances of the Chakma community. The dance expresses happiness, unity, celebration, and respect for tradition.\n\nDuring the performance, dancers usually wear traditional Chakma dress. The dance is often performed in groups, with graceful body movements and rhythmic steps. It is accompanied by traditional music and festival songs. The performance creates a joyful atmosphere and brings people together during community celebrations.\n\nBizu Dance is important because it preserves Chakma performance culture. It allows young people to learn about their traditions through music, movement, clothing, and community participation. It also presents Chakma culture beautifully in festivals and public cultural programs.',
    },
    {
      'community': 'Chakma',
      'title': 'Jhum Cultivation Tradition',
      'category': 'Living Wisdom / Traditional Knowledge',
      'image': 'assets/images/culturalArchive/chakma_jhum.png',
      'description':
          'Jhum cultivation is a traditional Chakma hill farming practice that preserves knowledge of land, seasons, crops, and community-based living.',
      'full':
          'Jhum cultivation is a traditional farming practice closely connected with Chakma hill life. It is also known as shifting cultivation. For a long time, many Chakma families depended on jhum farming for their livelihood, food, and seasonal lifestyle.\n\nIn this practice, a hill slope is selected for cultivation. The land is cleared, dried, and burned before planting crops. Different crops such as rice, maize, vegetables, sesame, cotton, and spices may be grown together in the same field. After using one area for a period, farmers move to another area and allow the previous land to recover.\n\nJhum cultivation requires deep knowledge of land, soil, rainfall, seasons, crop timing, and forest resources. Elders pass this knowledge to younger generations through experience and daily practice. It is not only a farming method; it is a complete way of life connected with food habits, community cooperation, and respect for nature.',
    },
    {
      'community': 'Chakma',
      'title': 'Chakma Traditional House: Mawnógawr',
      'category': 'Architecture & Lifestyle',
      'image': 'assets/images/culturalArchive/chakma_house.png',
      'description':
          'Mawnógawr is a traditional Chakma house made with bamboo, thatch, and wooden support, reflecting hill lifestyle, natural materials, and environmental adaptation.',
      'full':
          'The traditional Chakma house is often known as Mawnógawr. It reflects the lifestyle, environment, and practical knowledge of the Chakma people. These houses are traditionally built using natural materials such as bamboo, wood, and thatch.\n\nBamboo is commonly used for walls, floors, and structural parts of the house. Wood is used for support, and thatch is used for roofing. In hill areas, houses may be raised above the ground for safety, ventilation, and protection from rain or animals. This style of house is suitable for the natural environment of the hill regions.\n\nThe traditional house is connected with family life, cooking, weaving, storage, rest, and social gathering. It shows how Chakma people used locally available materials to create comfortable and practical living spaces. Even though many people now live in modern houses, Mawnógawr remains an important part of Chakma cultural memory.',
    },
    {
      'community': 'Marma',
      'title': 'Sangrai Festival',
      'category': 'Festival & Ritual',
      'image': 'assets/images/culturalArchive/marma_sangrai.png',
      'description':
          'Sangrai is the main New Year festival of the Marma people, celebrated with water-pouring, prayers, traditional food, cultural performances, and community bonding.',
      'full':
          'Sangrai is the most important traditional New Year festival of the Marma community. It is celebrated during mid-April and is closely connected with joy, purification, Buddhist values, family bonding, and community unity. The festival is especially famous for its water celebration, where people pour or splash water as a symbol of washing away the old year’s sorrow and welcoming a peaceful new year.\n\nThe first day of Sangrai is often connected with cleaning and decoration. Marma families clean their homes, prepare for the festival, and decorate houses with flowers. People also visit Buddhist monasteries, offer prayers, and show respect to monks and elders. This day creates a peaceful beginning for the New Year celebration.\n\nThe second day is usually the main celebration day. Young people take part in water-pouring activities, traditional games, cultural programs, songs, and dances. People wear traditional clothes and visit relatives and neighbours. The water celebration is not only for fun; it also carries the meaning of purity, blessing, and renewal.\n\nThe final day is connected with food, family gathering, religious activities, and social harmony. A traditional mixed vegetable dish called Hangbong is prepared during Sangrai. In many places, people also take part in the bathing ceremony of Buddha statues, light candles, and pray for peace and wellbeing. Sangrai is one of the strongest cultural symbols of the Marma people.',
    },
    {
      'community': 'Marma',
      'title': 'Marma Traditional Dress',
      'category': 'Traditional Dress & Textile',
      'image': 'assets/images/culturalArchive/marma_dress.png',
      'description':
          'Marma traditional dress represents identity, beauty, heritage, and community pride, especially during festivals, weddings, and religious events.',
      'full':
          'Marma traditional dress is an important part of Marma cultural identity. It reflects the community’s connection with Arakanese-Burmese heritage, Buddhist lifestyle, and hill culture. Marma people wear traditional clothing during festivals such as Sangrai, Buddhist religious programs, weddings, and cultural performances.\n\nMarma women traditionally wear a wrapped lower garment and upper cloth, often decorated with colourful patterns. The dress is usually elegant, bright, and comfortable for hill life. Jewellery, ornaments, and traditional hairstyles are also used during festivals and cultural events. Marma men also wear traditional garments during religious and cultural programs, especially on important occasions.\n\nThe dress is not only a fashion item. It carries identity, tradition, and community pride. The colours and patterns show cultural taste and artistic skill. During Sangrai and other public programs, traditional dress makes the Marma community visually distinct and helps younger generations stay connected with their roots.',
    },
    {
      'community': 'Marma',
      'title': 'Marma Dance and Music',
      'category': 'Music & Dance',
      'image': 'assets/images/culturalArchive/marma_dance.png',
      'description':
          'Marma dance and music preserve rhythm, language, dress, festival joy, and cultural identity through traditional performance.',
      'full':
          'Marma dance and music are important parts of Marma cultural life. These performances are commonly seen during Sangrai festival, Buddhist celebrations, wedding ceremonies, and community events. Marma dance usually expresses happiness, unity, respect, and cultural beauty.\n\nDuring cultural programs, dancers often wear traditional Marma clothing. Their movements are graceful and rhythmic, matching traditional songs and musical instruments. Marma music is often influenced by their Buddhist and Arakanese cultural background. Songs may express festival joy, nature, love, village life, and community feelings.\n\nMarma dance is not only entertainment. It is a way of preserving cultural memory. Through dance and music, young people learn about their community’s style, language, rhythm, dress, and social values. These performances also help present Marma culture to other communities in Bangladesh.',
    },
    {
      'community': 'Marma',
      'title': 'Marma Buddhist Rituals and Monastery Life',
      'category': 'Religion & Ritual',
      'image':
          'assets/images/culturalArchive/marma_buddhist_ritual.png',
      'description':
          'Marma Buddhist rituals are centred around monasteries, monks, prayers, offerings, festivals, and spiritual values of peace and respect.',
      'full':
          'Religion is one of the strongest parts of Marma cultural identity. Most Marma people follow Theravada Buddhism, and Buddhist rituals play an important role in their social and spiritual life. Monasteries are important religious and cultural centres in Marma villages.\n\nMarma people celebrate Buddhist festivals such as Buddha Purnima, Kathina, Prabarana Purnima, and other religious occasions. During these events, people visit monasteries, offer flowers, candles, food, and robes to monks, listen to religious teachings, and pray for peace and wellbeing. These rituals connect family life with spiritual discipline and community service.\n\nMonks hold a respected position in Marma society. Religious ceremonies are also connected with birth, marriage, death, and annual festivals. During Sangrai, people may take part in Buddha statue bathing rituals, candle lighting, monastery visits, and blessings from monks. These practices show the connection between festival celebration and Buddhist faith.',
    },
    {
      'community': 'Marma',
      'title': 'Marma Traditional House and Hill Lifestyle',
      'category': 'Architecture & Lifestyle',
      'image': 'assets/images/culturalArchive/marma_house.png',
      'description':
          'Marma traditional houses use bamboo, wood, and natural materials, reflecting hill lifestyle, environmental knowledge, and community living.',
      'full':
          'Traditional Marma houses reflect the community’s adaptation to hill environments, natural materials, and village life. In many Marma areas, houses are built using local materials such as bamboo, wood, and thatch. These materials are suitable for the hill region and easy to collect from the surrounding environment.\n\nMarma houses are often built on raised bamboo or wooden platforms. This structure helps protect the house from rainwater, insects, animals, and uneven ground. It also improves ventilation and keeps the house cooler in warm weather. In some areas, east-facing houses are traditionally preferred, showing how cultural belief and practical living are connected.\n\nThe house is not only a place for sleeping. It is connected with cooking, family gathering, weaving, storing food, receiving guests, and daily social life. The design of the house shows how the Marma people use environmental knowledge to create practical and comfortable living spaces.',
    },
    {
      'community': 'Garo',
      'title': 'Wangala Festival',
      'category': 'Festival & Ritual',
      'image': 'assets/images/culturalArchive/garo_wangala.png',
      'description':
          'Wangala is the traditional harvest festival of the Garo people, celebrated with thanksgiving, drums, dance, music, traditional dress, and community joy.',
      'full':
          'Wangala is one of the most famous and important traditional festivals of the Garo community. It is also known as the harvest festival of the Garos. The festival is connected with thanksgiving, agriculture, music, dance, and community celebration. It is traditionally celebrated after the harvest to thank the Creator or divine power for a good crop and to pray for future prosperity.\n\nDuring Wangala, people wear traditional Garo dress and gather for cultural programs. Music and dance are the main parts of the festival. The sound of drums, especially the traditional dama, creates a festive atmosphere. Men and women perform traditional dances together, and the celebration becomes a symbol of unity and joy.\n\nWangala is not only a festival of entertainment. It represents the agricultural life of the Garo people, their respect for nature, and their gratitude for food and harvest. It also helps the younger generation learn about Garo songs, dress, instruments, and community tradition. In Bangladesh and Meghalaya, Wangala remains one of the strongest cultural symbols of the Garo identity.',
    },
    {
      'community': 'Garo',
      'title': 'Garo Traditional Dress: Dakmanda',
      'category': 'Traditional Dress & Textile',
      'image': 'assets/images/culturalArchive/garo_dress.png',
      'description':
          'Dakmanda is a traditional Garo women’s garment, known for colourful patterns, cultural beauty, and strong connection with Garo identity.',
      'full':
          'Garo traditional dress is an important part of Garo identity and heritage. One of the most well-known traditional garments of Garo women is Dakmanda. It is usually worn around the lower part of the body and is often decorated with colourful designs and patterns. During festivals such as Wangala, women wear Dakmanda with traditional ornaments, making the dress a strong visual symbol of Garo culture.\n\nTraditional Garo clothing is closely connected with weaving, beauty, and community pride. The colours and patterns of the dress reflect artistic skill and cultural taste. In cultural programs, dress helps identify the community and presents the beauty of Garo heritage.\n\nGaro men also wear traditional clothing during festivals and performances. In dance and cultural events, both men’s and women’s attire becomes part of the performance. The dress is not only used for covering the body; it carries memory, identity, and respect for tradition.',
    },
    {
      'community': 'Garo',
      'title': 'Garo Dance and Drumming',
      'category': 'Music & Dance',
      'image': 'assets/images/culturalArchive/garo_dance.png',
      'description':
          'Garo dance and drumming preserve rhythm, festival joy, traditional music, group performance, and cultural identity.',
      'full':
          'Dance and drumming are central parts of Garo cultural life. During Wangala and other cultural events, Garo people perform traditional dances with music, rhythm, and group participation. The dance expresses joy, unity, gratitude, and respect for tradition.\n\nThe traditional drum, often called dama, is one of the most important instruments in Garo cultural performance. Its sound gives rhythm to the dance and creates the main festival mood. During Wangala, groups of dancers move together in a coordinated way while the drums are played. The performance usually includes colourful traditional dress, ornaments, and festive decoration.\n\nGaro dance is important because it preserves body movement, musical rhythm, festival memory, and community identity. Young people learn the tradition by watching and joining performances. These dances also introduce Garo culture to other communities through festivals, university programs, and public cultural events.',
    },
    {
      'community': 'Garo',
      'title': 'Garo Matrilineal Society',
      'category': 'Social Tradition / Living Wisdom',
      'image': 'assets/images/culturalArchive/garo_matrilineal.png',
      'description':
          'The Garo matrilineal system passes clan identity and inheritance through the mother’s line, making it a unique part of Garo social tradition.',
      'full':
          'The Garo community is well known for its matrilineal social system. In this system, family identity and clan connection pass through the mother’s line. Children usually take the clan title of their mother. Property inheritance is also traditionally connected with daughters, especially a selected daughter known as Nokna or Nakna. In many families, the youngest daughter is selected for this role.\n\nThis does not mean that only women control everything in society. In many cases, men still manage family responsibilities and social matters, but inheritance and family line are strongly connected with women. The husband often lives with or near the wife’s family after marriage, which is different from many other communities in Bangladesh.\n\nThe matrilineal system is one of the most unique parts of Garo heritage. It shows a different way of understanding family, property, responsibility, and community belonging. It also gives importance to women’s position in family continuity and cultural identity.',
    },
    {
      'community': 'Garo',
      'title': 'Nokpante and Traditional Village Life',
      'category': 'Architecture & Lifestyle',
      'image': 'assets/images/culturalArchive/garo_nokpante.png',
      'description':
          'Nokpante was a traditional Garo youth house where young men learned discipline, social responsibility, cultural duties, and community values.',
      'full':
          'Nokpante was a traditional bachelor dormitory or youth house in Garo society. It was mainly used as a place where unmarried young men stayed, learned discipline, received training, and prepared for social responsibilities. In traditional Garo life, Nokpante was not only a sleeping place; it was an institution for learning community values.\n\nYoung men learned different skills through Nokpante life, including discipline, social behaviour, protection of the village, farming support, music, dance, and cultural duties. It helped them become responsible members of society. Elders and experienced members guided the younger generation through advice, stories, and practical learning.\n\nNokpante is important because it shows how Garo society traditionally educated young people outside formal schools. It was connected with social training, cultural knowledge, and community responsibility. Although this practice is less common today, it remains an important part of Garo cultural memory.',
    },
  ];

  @override
  void initState() {
    super.initState();
    fetchApprovedArchiveItems();
  }

  Future<void> fetchApprovedArchiveItems() async {
    try {
      setState(() {
        loadingApprovedItems = true;
      });

      final data = await supabase
          .from('vault_submissions')
          .select()
          .eq('content_type', 'cultural_archive')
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
        approvedArchiveItems = fetchedItems;
        loadingApprovedItems = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingApprovedItems = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load approved archive: $e'),
        ),
      );
    }
  }

  List<Map<String, String>> get allArchiveItems {
    return [
      ...archiveItems,
      ...approvedArchiveItems,
    ];
  }

  List<Map<String, String>> get filteredItems {
    return allArchiveItems.where((item) {
      return item['community'] == selectedCommunity;
    }).toList();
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

  void showFullStory(Map<String, String> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.42,
          maxChildSize: 0.90,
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
                  'Cultural Archive',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: orange,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Festivals, traditions and cultural memories',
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
            onTap: fetchApprovedArchiveItems,
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: loadingApprovedItems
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

  Widget archiveImage(Map<String, String> item) {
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

  Widget archiveCard(Map<String, String> item) {
    return GestureDetector(
      onTap: () {
        showFullStory(item);
      },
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
              child: archiveImage(item),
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
                      textAlign: TextAlign.left,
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

  Widget archiveList() {
    final data = filteredItems;

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 26, 26, 112),
      child: Column(
        children: [
          if (loadingApprovedItems)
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
                'No archive content found.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textGrey,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            for (final item in data) archiveCard(item),
        ],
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
                RefreshIndicator(
                  color: orange,
                  onRefresh: fetchApprovedArchiveItems,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        headerSection(),
                        communityTabs(),
                        archiveList(),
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