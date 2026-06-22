import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'homePage.dart';
import 'vaultPage.dart';
import 'marketplacePage.dart';
import 'communityPage.dart';
import 'profilePage.dart';

class LanguageVaultPage extends StatefulWidget {
  const LanguageVaultPage({super.key});

  @override
  State<LanguageVaultPage> createState() => _LanguageVaultPageState();
}

class _LanguageVaultPageState extends State<LanguageVaultPage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);

  final SupabaseClient supabase = Supabase.instance.client;

  String selectedLanguage = 'Chakma';
  final searchController = TextEditingController();

  bool loadingApprovedWords = false;
  List<Map<String, String>> approvedLanguageWords = [];

  final List<Map<String, String>> words = [
    {'language': 'Chakma', 'word': 'Biju', 'english': 'New Year Festival', 'bangla': 'নববর্ষ উৎসব'},
    {'language': 'Chakma', 'word': 'Jhu Jhu', 'english': 'Greeting / Namaskar', 'bangla': 'নমস্কার / শুভেচ্ছা'},
    {'language': 'Chakma', 'word': 'Mui', 'english': 'I / Me', 'bangla': 'আমি'},
    {'language': 'Chakma', 'word': 'Tui', 'english': 'You', 'bangla': 'তুমি'},
    {'language': 'Chakma', 'word': 'Tuimi', 'english': 'You all', 'bangla': 'তোমরা'},
    {'language': 'Chakma', 'word': 'Aami', 'english': 'We', 'bangla': 'আমরা'},
    {'language': 'Chakma', 'word': 'Ongma', 'english': 'Friend', 'bangla': 'বন্ধু'},
    {'language': 'Chakma', 'word': 'Sumui', 'english': 'Welcome', 'bangla': 'স্বাগতম'},
    {'language': 'Chakma', 'word': 'Itche', 'english': 'Today', 'bangla': 'আজ'},
    {'language': 'Chakma', 'word': 'Hilliya', 'english': 'Tomorrow / Yesterday', 'bangla': 'আগামীকাল / গতকাল'},
    {'language': 'Chakma', 'word': 'Porso', 'english': 'Day after tomorrow', 'bangla': 'পরশু'},
    {'language': 'Chakma', 'word': 'Pohor', 'english': 'Day', 'bangla': 'দিন'},
    {'language': 'Chakma', 'word': 'Hittey', 'english': 'Why', 'bangla': 'কেন'},
    {'language': 'Chakma', 'word': 'Hokke', 'english': 'When', 'bangla': 'কখন'},
    {'language': 'Chakma', 'word': 'Homoley', 'english': 'Which day', 'bangla': 'কোন দিন'},
    {'language': 'Chakma', 'word': 'Honna', 'english': 'Who', 'bangla': 'কে'},
    {'language': 'Chakma', 'word': 'He', 'english': 'What', 'bangla': 'কী'},
    {'language': 'Chakma', 'word': 'Gorar', 'english': 'Doing', 'bangla': 'করা / করছো'},
    {'language': 'Chakma', 'word': 'Undur', 'english': 'Rat', 'bangla': 'ইঁদুর'},
    {'language': 'Chakma', 'word': 'Hongelo', 'english': 'Crab', 'bangla': 'কাঁকড়া'},
    {'language': 'Chakma', 'word': 'Kaini', 'english': 'Meaning', 'bangla': 'অর্থ'},
    {'language': 'Chakma', 'word': 'Manussun', 'english': 'Human beings / People', 'bangla': 'মানুষজন'},
    {'language': 'Chakma', 'word': 'Sadingori', 'english': 'Free / Independently', 'bangla': 'স্বাধীনভাবে'},
    {'language': 'Chakma', 'word': 'Morjada', 'english': 'Dignity / Respect', 'bangla': 'মর্যাদা'},
    {'language': 'Chakma', 'word': 'Odhikar', 'english': 'Rights', 'bangla': 'অধিকার'},
    {'language': 'Chakma', 'word': 'Jonmo', 'english': 'Birth', 'bangla': 'জন্ম'},
    {'language': 'Chakma', 'word': 'Bibek', 'english': 'Conscience', 'bangla': 'বিবেক'},
    {'language': 'Chakma', 'word': 'Buddi', 'english': 'Intelligence / Reason', 'bangla': 'বুদ্ধি'},
    {'language': 'Chakma', 'word': 'Dol', 'english': 'Group / Community', 'bangla': 'দল / সম্প্রদায়'},
    {'language': 'Chakma', 'word': 'Usit', 'english': 'Should / Proper', 'bangla': 'উচিত'},

    {'language': 'Marma', 'word': 'Rowa', 'english': 'Village', 'bangla': 'গ্রাম'},
    {'language': 'Marma', 'word': 'Jaale', 'english': 'What', 'bangla': 'কী'},
    {'language': 'Marma', 'word': 'Maiek', 'english': 'You', 'bangla': 'তুমি'},
    {'language': 'Marma', 'word': 'Fungti', 'english': 'Pen', 'bangla': 'কলম'},
    {'language': 'Marma', 'word': 'Khedaing', 'english': 'Pencil', 'bangla': 'পেন্সিল'},
    {'language': 'Marma', 'word': 'Aangi', 'english': 'Shirt', 'bangla': 'জামা'},
    {'language': 'Marma', 'word': 'Nako Na Lori', 'english': 'I love you', 'bangla': 'আমি তোমাকে ভালোবাসি'},
    {'language': 'Marma', 'word': 'Kola', 'english': 'Bengali person', 'bangla': 'বাঙালি মানুষ'},
    {'language': 'Marma', 'word': 'Kola TaP', 'english': 'Chakma people', 'bangla': 'চাকমা জাতি / চাকমা মানুষ'},
    {'language': 'Marma', 'word': 'Kowa', 'english': 'Big washing basin', 'bangla': 'কাপড় ধোয়ার বড় পাত্র'},
    {'language': 'Marma', 'word': 'KowachoiN', 'english': 'Laundry', 'bangla': 'ধোপার দোকান / লন্ড্রি'},
    {'language': 'Marma', 'word': 'KowaTe', 'english': 'Washerman', 'bangla': 'ধোপা'},
    {'language': 'Marma', 'word': 'Ko', 'english': 'Own / Self', 'bangla': 'নিজের / নিজ'},
    {'language': 'Marma', 'word': 'Ko ma ko', 'english': 'By oneself', 'bangla': 'নিজে নিজে'},
    {'language': 'Marma', 'word': 'Ko pre', 'english': 'Home province / Home', 'bangla': 'নিজের দেশ / বাড়ি'},
    {'language': 'Marma', 'word': 'Kaja', 'english': 'Play', 'bangla': 'খেলা করা'},
    {'language': 'Marma', 'word': 'Kaja jara', 'english': 'Toy / Plaything', 'bangla': 'খেলনা'},
    {'language': 'Marma', 'word': 'Ka', 'english': 'Block / Guard', 'bangla': 'বাধা দেওয়া / রক্ষা করা'},
    {'language': 'Marma', 'word': 'Ka', 'english': 'Hide with curtain', 'bangla': 'পর্দা দিয়ে লুকানো'},
    {'language': 'Marma', 'word': 'Ka', 'english': 'Dance', 'bangla': 'নাচ করা'},
    {'language': 'Marma', 'word': 'Kan', 'english': 'Roast', 'bangla': 'কাবাব করা / ভাজা'},
    {'language': 'Marma', 'word': 'Kanju', 'english': 'Skewer', 'bangla': 'কাবাবের শিক'},
    {'language': 'Marma', 'word': 'Kya', 'english': 'Fall', 'bangla': 'পড়া'},
    {'language': 'Marma', 'word': 'KyaP', 'english': 'Boil', 'bangla': 'সিদ্ধ হওয়া'},
    {'language': 'Marma', 'word': 'KyaP', 'english': 'Memorise / Learn by heart', 'bangla': 'মুখস্থ করা'},
    {'language': 'Marma', 'word': 'KyaPruN', 'english': 'Kitchen room', 'bangla': 'রান্না ঘরের রুম'},
    {'language': 'Marma', 'word': 'KyaN', 'english': 'Technique', 'bangla': 'কৌশল'},
    {'language': 'Marma', 'word': 'KyaN', 'english': 'Practice / Meditate', 'bangla': 'চর্চা করা / ধ্যান করা'},
    {'language': 'Marma', 'word': 'KyONta', 'english': 'Student', 'bangla': 'ছাত্র'},
    {'language': 'Marma', 'word': 'KyONTuma', 'english': 'Female student', 'bangla': 'ছাত্রী'},

    {'language': 'Garo', 'word': 'Anga', 'english': 'I / Me', 'bangla': 'আমি'},
    {'language': 'Garo', 'word': 'Na·a', 'english': 'You', 'bangla': 'তুমি'},
    {'language': 'Garo', 'word': 'Bi·a', 'english': 'He / She', 'bangla': 'সে'},
    {'language': 'Garo', 'word': 'Chinga', 'english': 'We', 'bangla': 'আমরা'},
    {'language': 'Garo', 'word': 'Bisong', 'english': 'They', 'bangla': 'তারা'},
    {'language': 'Garo', 'word': 'Sal', 'english': 'Day / Sun', 'bangla': 'দিন / সূর্য'},
    {'language': 'Garo', 'word': 'Wal', 'english': 'Night', 'bangla': 'রাত'},
    {'language': 'Garo', 'word': 'Da·sal', 'english': 'Today', 'bangla': 'আজ'},
    {'language': 'Garo', 'word': 'Mejao', 'english': 'Yesterday', 'bangla': 'গতকাল'},
    {'language': 'Garo', 'word': 'Ambin', 'english': 'Tomorrow', 'bangla': 'আগামীকাল'},
    {'language': 'Garo', 'word': 'I·a', 'english': 'This', 'bangla': 'এটা / এই'},
    {'language': 'Garo', 'word': 'U·a', 'english': 'That', 'bangla': 'ওটা / ওই'},
    {'language': 'Garo', 'word': 'Bano', 'english': 'Where', 'bangla': 'কোথায়'},
    {'language': 'Garo', 'word': 'Basiko', 'english': 'When', 'bangla': 'কখন'},
    {'language': 'Garo', 'word': 'Maina', 'english': 'Why', 'bangla': 'কেন'},
    {'language': 'Garo', 'word': 'Sa', 'english': 'Who', 'bangla': 'কে'},
    {'language': 'Garo', 'word': 'Hoe', 'english': 'Yes', 'bangla': 'হ্যাঁ'},
    {'language': 'Garo', 'word': 'Nam·a', 'english': 'Good', 'bangla': 'ভালো'},
    {'language': 'Garo', 'word': 'Namja', 'english': 'Bad', 'bangla': 'খারাপ'},
    {'language': 'Garo', 'word': 'Dal·a', 'english': 'Big', 'bangla': 'বড়'},
    {'language': 'Garo', 'word': 'Chona', 'english': 'Small', 'bangla': 'ছোট'},
    {'language': 'Garo', 'word': 'Chi', 'english': 'Water', 'bangla': 'পানি'},
    {'language': 'Garo', 'word': 'Mi', 'english': 'Rice', 'bangla': 'ভাত / ধান'},
    {'language': 'Garo', 'word': 'Cha', 'english': 'Tea', 'bangla': 'চা'},
    {'language': 'Garo', 'word': 'Wa·a', 'english': 'Bamboo', 'bangla': 'বাঁশ'},
    {'language': 'Garo', 'word': 'Bijak', 'english': 'Leaf', 'bangla': 'পাতা'},
    {'language': 'Garo', 'word': 'Bibal', 'english': 'Flower', 'bangla': 'ফুল'},
    {'language': 'Garo', 'word': 'Bite', 'english': 'Fruit', 'bangla': 'ফল'},
    {'language': 'Garo', 'word': 'Na·tok', 'english': 'Fish', 'bangla': 'মাছ'},
    {'language': 'Garo', 'word': 'Achak', 'english': 'Dog', 'bangla': 'কুকুর'},
  ];

  @override
  void initState() {
    super.initState();
    fetchApprovedLanguageWords();
  }

  Future<void> fetchApprovedLanguageWords() async {
    try {
      setState(() {
        loadingApprovedWords = true;
      });

      final data = await supabase
          .from('vault_submissions')
          .select()
          .eq('content_type', 'language')
          .eq('status', 'approved')
          .order('created_at', ascending: false);

      final fetchedWords = List<Map<String, dynamic>>.from(data).map((item) {
        return {
          'language': item['community']?.toString() ?? '',
          'word': item['word']?.toString() ?? '',
          'bangla': item['bangla_meaning']?.toString() ?? '',
          'english': item['english_meaning']?.toString() ?? '',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        approvedLanguageWords = fetchedWords;
        loadingApprovedWords = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingApprovedWords = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load approved words: $e'),
        ),
      );
    }
  }

  List<Map<String, String>> get allWords {
    return [
      ...words,
      ...approvedLanguageWords,
    ];
  }

  List<Map<String, String>> get filteredWords {
    final search = searchController.text.trim().toLowerCase();

    return allWords.where((item) {
      final sameLanguage = item['language'] == selectedLanguage;

      final word = item['word']?.toLowerCase() ?? '';
      final english = item['english']?.toLowerCase() ?? '';
      final bangla = item['bangla'] ?? '';

      final matchSearch = search.isEmpty ||
          word.contains(search) ||
          english.contains(search) ||
          bangla.contains(search);

      return sameLanguage && matchSearch;
    }).toList();
  }

  Map<String, String> get currentAlphabet {
    if (selectedLanguage == 'Chakma') {
      return {
        'title': 'Chakma Script',
        'script':
            '𑄃 𑄄 𑄅 𑄆 𑄇 𑄈 𑄉 𑄊 𑄋 𑄌 𑄍 𑄎 𑄏 𑄐 𑄑 𑄒 𑄓 𑄔 𑄕 𑄖 𑄗 𑄘 𑄙 𑄚 𑄛 𑄜 𑄝 𑄞 𑄟 𑄠 𑄡 𑄢 𑄣 𑄤 𑄥 𑄦',
        'note': 'Traditional Chakma script, also known as Ajhā Pāṭh / Ojhapath.',
      };
    } else if (selectedLanguage == 'Marma') {
      return {
        'title': 'Marma Script',
        'script':
            'က ခ ဂ ဃ င စ ဆ ဇ ဈ ဉ ည ဋ ဌ ဍ ဎ ဏ တ ထ ဒ ဓ န ပ ဖ ဗ ဘ မ ယ ရ လ ဝ သ ဟ အ',
        'note': 'Marma is commonly written with Burmese / Myanmar characters.',
      };
    } else {
      return {
        'title': 'Garo Alphabet',
        'script': 'A B Ch D E G H I J K L M N O P R S T U W ·',
        'note':
            'Garo commonly uses a Latin-based alphabet. The dot · marks a glottal stop.',
      };
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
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
                  'Language Vault',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Words, meanings and native scripts',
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
            onTap: fetchApprovedLanguageWords,
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4EA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: loadingApprovedWords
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

  Widget searchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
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
            Icon(
              Icons.search_rounded,
              color: textGrey,
              size: 25,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: TextField(
                controller: searchController,
                onChanged: (_) {
                  setState(() {});
                },
                style: TextStyle(
                  color: textDark,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search words...',
                  hintStyle: TextStyle(
                    color: textGrey.withOpacity(0.75),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            if (searchController.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  setState(() {
                    searchController.clear();
                  });
                },
                child: Icon(
                  Icons.close_rounded,
                  color: textGrey,
                  size: 21,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget languageTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 26, 26, 0),
      child: Row(
        children: [
          languageButton('Chakma'),
          const SizedBox(width: 12),
          languageButton('Marma'),
          const SizedBox(width: 12),
          languageButton('Garo'),
        ],
      ),
    );
  }

  Widget languageButton(String language) {
    final bool selected = selectedLanguage == language;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedLanguage = language;
            searchController.clear();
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
            language,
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

  Widget alphabetSection() {
    final data = currentAlphabet;

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF2),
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
            Row(
              children: [
                Icon(
                  Icons.menu_book_rounded,
                  color: darkGreen,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  data['title']!,
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              data['script']!,
              style: TextStyle(
                color: textDark,
                fontSize: selectedLanguage == 'Garo' ? 17 : 20,
                fontWeight: FontWeight.w700,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              data['note']!,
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
    );
  }

  Widget wordCard(Map<String, String> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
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
        children: [
          wordRow('Word:', item['word'] ?? '', true),
          const SizedBox(height: 10),
          wordRow('Bangla:', item['bangla'] ?? '', false),
          const SizedBox(height: 10),
          wordRow('Language:', item['language'] ?? '', false),
          const SizedBox(height: 10),
          wordRow('English:', item['english'] ?? '', false),
        ],
      ),
    );
  }

  Widget wordRow(String label, String value, bool mainWord) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 78,
          child: Text(
            label,
            style: TextStyle(
              color: textDark,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: mainWord ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: mainWord ? darkGreen : textDark,
              fontSize: mainWord ? 20 : 14,
              fontWeight: mainWord ? FontWeight.w900 : FontWeight.w500,
              height: 1.25,
            ),
          ),
        ),
      ],
    );
  }

  Widget wordList() {
    final data = filteredWords;

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 112),
      child: Column(
        children: [
          if (loadingApprovedWords)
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
                'No words found.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textGrey,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            for (final item in data) wordCard(item),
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
                  color: darkGreen,
                  onRefresh: fetchApprovedLanguageWords,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        headerSection(),
                        searchBox(),
                        languageTabs(),
                        alphabetSection(),
                        wordList(),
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