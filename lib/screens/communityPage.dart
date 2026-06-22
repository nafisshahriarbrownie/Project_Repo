import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'homePage.dart';
import 'vaultPage.dart';
import 'marketplacePage.dart';
import 'profilePage.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color textDark = const Color(0xFF30313D);
  final Color textGrey = const Color(0xFF60636F);
  final Color orange = const Color(0xFFD97706);

  final SupabaseClient supabase = Supabase.instance.client;
  final ImagePicker imagePicker = ImagePicker();

  final postController = TextEditingController();

  bool loading = true;
  bool joining = false;
  bool posting = false;
  bool postsLoading = false;
  bool imagePicking = false;

  String? selectedCommunity;

  Uint8List? selectedPostImageBytes;
  String? selectedPostImageName;

  List<String> joinedCommunities = [];
  List<Map<String, dynamic>> posts = [];
  Map<String, Map<String, dynamic>> postUserProfiles = {};

  Map<String, int> likeCounts = {};
  Set<String> likedPostIds = {};

  final List<Map<String, dynamic>> communities = [
    {
      'name': 'Chakma',
      'subtitle': 'Connect with Chakma culture, stories and people.',
      'icon': Icons.terrain_rounded,
      'color': Color(0xFF0B5A2A),
    },
    {
      'name': 'Marma',
      'subtitle': 'Share Marma traditions, events and community updates.',
      'icon': Icons.forest_rounded,
      'color': Color(0xFFD97706),
    },
    {
      'name': 'Garo',
      'subtitle': 'Discover Garo wisdom, lifestyle and community posts.',
      'icon': Icons.groups_2_rounded,
      'color': Color(0xFF44104A),
    },
  ];

  @override
  void initState() {
    super.initState();
    loadJoinedCommunities();
  }

  @override
  void dispose() {
    postController.dispose();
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

  String userName(Map<String, dynamic> post) {
    final userId = post['user_id']?.toString();

    if (userId == null) {
      return 'Unknown User';
    }

    return postUserProfiles[userId]?['name']?.toString() ?? 'Unknown User';
  }

  String userCommunity(Map<String, dynamic> post) {
    final userId = post['user_id']?.toString();

    if (userId == null) {
      return safeText(post['community'], 'Community');
    }

    return postUserProfiles[userId]?['community']?.toString() ??
        safeText(post['community'], 'Community');
  }

  String userAvatarUrl(Map<String, dynamic> post) {
    final userId = post['user_id']?.toString();

    if (userId == null) {
      return '';
    }

    return postUserProfiles[userId]?['avatar_url']?.toString() ?? '';
  }

  Future<void> pickPostImage() async {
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
        selectedPostImageBytes = bytes;
        selectedPostImageName = image.name;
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

  void removePostImage() {
    setState(() {
      selectedPostImageBytes = null;
      selectedPostImageName = null;
    });
  }

  Future<void> loadJoinedCommunities() async {
    try {
      setState(() {
        loading = true;
      });

      final user = supabase.auth.currentUser;

      if (user == null) {
        if (!mounted) return;

        setState(() {
          joinedCommunities = [];
          selectedCommunity = null;
          loading = false;
        });

        return;
      }

      final data = await supabase
          .from('community_members')
          .select('community')
          .eq('user_id', user.id)
          .order('created_at', ascending: true);

      final joined = List<Map<String, dynamic>>.from(data)
          .map((item) => item['community'].toString())
          .toList();

      if (!mounted) return;

      setState(() {
        joinedCommunities = joined;
        selectedCommunity = joined.isNotEmpty ? joined.first : null;
        loading = false;
      });

      if (selectedCommunity != null) {
        fetchPosts(selectedCommunity!);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load communities: $e'),
        ),
      );
    }
  }

  Future<void> joinCommunity(String community) async {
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
        joining = true;
      });

      await supabase.from('community_members').upsert({
        'user_id': user.id,
        'community': community,
      });

      if (!mounted) return;

      setState(() {
        joining = false;
        if (!joinedCommunities.contains(community)) {
          joinedCommunities.add(community);
        }
        selectedCommunity = community;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Joined $community community'),
        ),
      );

      fetchPosts(community);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        joining = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Join failed: $e'),
        ),
      );
    }
  }

  Future<void> fetchPosts(String community) async {
    try {
      setState(() {
        postsLoading = true;
      });

      final data = await supabase
          .from('community_posts')
          .select(
            'id, user_id, community, content, image_url, image_path, created_at',
          )
          .eq('community', community)
          .order('created_at', ascending: false);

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
            .select('id, name, community, avatar_url')
            .inFilter('id', userIds);

        for (final profile in List<Map<String, dynamic>>.from(profileData)) {
          profileMap[profile['id'].toString()] = profile;
        }
      }

      if (!mounted) return;

      setState(() {
        posts = postList;
        postUserProfiles = profileMap;
        postsLoading = false;
      });

      fetchLikesForPosts(postList);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        postsLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load posts: $e'),
        ),
      );
    }
  }

  Future<void> fetchLikesForPosts(List<Map<String, dynamic>> postList) async {
    final user = supabase.auth.currentUser;

    final postIds = postList
        .map((post) => post['id']?.toString())
        .where((id) => id != null && id.isNotEmpty)
        .cast<String>()
        .toList();

    if (postIds.isEmpty) {
      if (!mounted) return;

      setState(() {
        likeCounts = {};
        likedPostIds = {};
      });
      return;
    }

    try {
      final likesData = await supabase
          .from('community_post_likes')
          .select('post_id, user_id')
          .inFilter('post_id', postIds);

      final likes = List<Map<String, dynamic>>.from(likesData);

      final Map<String, int> countMap = {};
      final Set<String> likedSet = {};

      for (final like in likes) {
        final postId = like['post_id']?.toString();
        final userId = like['user_id']?.toString();

        if (postId == null) continue;

        countMap[postId] = (countMap[postId] ?? 0) + 1;

        if (user != null && userId == user.id) {
          likedSet.add(postId);
        }
      }

      if (!mounted) return;

      setState(() {
        likeCounts = countMap;
        likedPostIds = likedSet;
      });
    } catch (e) {
      debugPrint('Fetch likes failed: $e');
    }
  }

  Future<void> toggleLike(Map<String, dynamic> post) async {
    final user = supabase.auth.currentUser;
    final postId = post['id']?.toString();

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must login first'),
        ),
      );
      return;
    }

    if (postId == null) return;

    final alreadyLiked = likedPostIds.contains(postId);

    try {
      if (alreadyLiked) {
        await supabase
            .from('community_post_likes')
            .delete()
            .eq('post_id', postId)
            .eq('user_id', user.id);

        setState(() {
          likedPostIds.remove(postId);
          likeCounts[postId] = (likeCounts[postId] ?? 1) - 1;

          if ((likeCounts[postId] ?? 0) < 0) {
            likeCounts[postId] = 0;
          }
        });
      } else {
        await supabase.from('community_post_likes').insert({
          'post_id': postId,
          'user_id': user.id,
        });

        setState(() {
          likedPostIds.add(postId);
          likeCounts[postId] = (likeCounts[postId] ?? 0) + 1;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Like failed: $e'),
        ),
      );
    }
  }

  Future<void> createPost() async {
    final content = postController.text.trim();
    final community = selectedCommunity;
    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must login first'),
        ),
      );
      return;
    }

    if (community == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Join a community first'),
        ),
      );
      return;
    }

    if (content.length < 2 && selectedPostImageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Write something or add an image first'),
        ),
      );
      return;
    }

    try {
      setState(() {
        posting = true;
      });

      String? imageUrl;
      String? imagePath;

      if (selectedPostImageBytes != null && selectedPostImageName != null) {
        final extension = getImageExtension(selectedPostImageName!);
        final contentType = getImageContentType(selectedPostImageName!);

        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${user.id}.$extension';

        imagePath = '${user.id}/$fileName';

        await supabase.storage.from('community-post-images').uploadBinary(
              imagePath,
              selectedPostImageBytes!,
              fileOptions: FileOptions(
                contentType: contentType,
                upsert: false,
              ),
            );

        imageUrl = supabase.storage
            .from('community-post-images')
            .getPublicUrl(imagePath);
      }

      await supabase.from('community_posts').insert({
        'user_id': user.id,
        'community': community,
        'content': content.isEmpty ? 'Image post' : content,
        'image_url': imageUrl,
        'image_path': imagePath,
      });

      postController.clear();

      if (!mounted) return;

      setState(() {
        posting = false;
        selectedPostImageBytes = null;
        selectedPostImageName = null;
      });

      fetchPosts(community);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        posting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Post failed: $e'),
        ),
      );
    }
  }

  Widget userAvatar(Map<String, dynamic> post) {
    final avatar = userAvatarUrl(post).trim();

    if (avatar.isEmpty) {
      return CircleAvatar(
        radius: 22,
        backgroundColor: const Color(0xFFEFF4EA),
        child: Icon(
          Icons.person,
          color: darkGreen,
          size: 23,
        ),
      );
    }

    return CircleAvatar(
      radius: 22,
      backgroundColor: const Color(0xFFEFF4EA),
      backgroundImage: NetworkImage(avatar),
      onBackgroundImageError: (_, __) {},
      child: const SizedBox(),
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
                  'Community',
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
                  'Join, share, and connect with people',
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
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFFEFF4EA),
            child: Icon(
              Icons.groups_2_rounded,
              color: darkGreen,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget communityCard(Map<String, dynamic> community) {
    final name = community['name'].toString();
    final bool joined = joinedCommunities.contains(name);
    final bool active = selectedCommunity == name;
    final Color cardColor = community['color'] as Color;

    return GestureDetector(
      onTap: joining
          ? null
          : () {
              if (joined) {
                setState(() {
                  selectedCommunity = name;
                });

                fetchPosts(name);
              } else {
                joinCommunity(name);
              }
            },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFEFF4EA) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? darkGreen.withOpacity(0.35) : Colors.grey.shade200,
            width: active ? 1.4 : 1,
          ),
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
            Container(
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                color: cardColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                community['icon'] as IconData,
                color: cardColor,
                size: 30,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$name Community',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    community['subtitle'].toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textGrey,
                      fontSize: 12.5,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 30,
                    width: joined ? 92 : 118,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: joined ? darkGreen : orange,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      joined ? 'Joined' : 'Join Community',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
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
  }

  Widget communitiesSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
      child: Column(
        children: [
          for (final community in communities) communityCard(community),
        ],
      ),
    );
  }

  Widget postImagePickerBox() {
    return GestureDetector(
      onTap: imagePicking || posting ? null : pickPostImage,
      child: Container(
        height: selectedPostImageBytes == null ? 46 : 155,
        width: double.infinity,
        margin: const EdgeInsets.only(top: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4EA),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: darkGreen.withOpacity(0.15),
          ),
        ),
        child: imagePicking
            ? Center(
                child: CircularProgressIndicator(
                  color: darkGreen,
                  strokeWidth: 2.3,
                ),
              )
            : selectedPostImageBytes == null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        color: darkGreen,
                        size: 21,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Add Image',
                        style: TextStyle(
                          color: darkGreen,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  )
                : Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.memory(
                          selectedPostImageBytes!,
                          height: 155,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        right: 10,
                        top: 10,
                        child: GestureDetector(
                          onTap: removePostImage,
                          child: Container(
                            height: 30,
                            width: 30,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.55),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget createPostCard() {
    if (selectedCommunity == null) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 8, 26, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8EC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFFE0B8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Post in $selectedCommunity Community',
              style: TextStyle(
                color: textDark,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: postController,
              maxLines: 4,
              enabled: !posting,
              style: TextStyle(
                color: textDark,
                fontSize: 14,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Write something for the community...',
                hintStyle: TextStyle(
                  color: textGrey.withOpacity(0.75),
                  fontSize: 13.5,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: darkGreen, width: 1.4),
                ),
              ),
            ),
            postImagePickerBox(),
            const SizedBox(height: 13),
            SizedBox(
              height: 45,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: posting ? null : createPost,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  disabledBackgroundColor: darkGreen.withOpacity(0.55),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: posting
                    ? const SizedBox(
                        height: 21,
                        width: 21,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.3,
                        ),
                      )
                    : const Text(
                        'Add Post',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget postImageView(Map<String, dynamic> post) {
    final imageUrl = post['image_url']?.toString().trim();

    if (imageUrl == null || imageUrl.isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 13),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          imageUrl,
          height: 180,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4EA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.broken_image_outlined,
                color: darkGreen,
                size: 35,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget postCard(Map<String, dynamic> post) {
    final content = safeText(post['content'], '');
    final postId = post['id']?.toString() ?? '';
    final bool liked = likedPostIds.contains(postId);
    final int likes = likeCounts[postId] ?? 0;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              userAvatar(post),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName(post),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      userCommunity(post),
                      style: TextStyle(
                        color: darkGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              content,
              style: TextStyle(
                color: textDark,
                fontSize: 14,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          postImageView(post),
          const SizedBox(height: 14),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  toggleLike(post);
                },
                child: Row(
                  children: [
                    Icon(
                      liked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: liked ? Colors.red : textGrey,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      likes == 0 ? 'Like' : '$likes Likes',
                      style: TextStyle(
                        color: liked ? Colors.red : textGrey,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget postsSection() {
    if (selectedCommunity == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(26, 18, 26, 120),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8EC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFFE0B8)),
          ),
          child: Text(
            'Join a community first to see posts and share updates.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textDark,
              fontSize: 13.5,
              height: 1.4,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    if (postsLoading) {
      return Padding(
        padding: const EdgeInsets.only(top: 38, bottom: 130),
        child: Center(
          child: CircularProgressIndicator(
            color: darkGreen,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$selectedCommunity Posts',
            style: TextStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          if (posts.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                'No posts yet. Be the first to post.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textGrey,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            for (final post in posts) postCard(post),
        ],
      ),
    );
  }

  Widget bottomNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool active = index == 3;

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
                if (loading)
                  Center(
                    child: CircularProgressIndicator(
                      color: darkGreen,
                    ),
                  )
                else
                  RefreshIndicator(
                    color: darkGreen,
                    onRefresh: () async {
                      await loadJoinedCommunities();

                      if (selectedCommunity != null) {
                        await fetchPosts(selectedCommunity!);
                      }
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          headerSection(),
                          communitiesSection(),
                          createPostCard(),
                          postsSection(),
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