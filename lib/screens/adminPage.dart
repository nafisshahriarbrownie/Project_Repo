import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/loginPage.dart';

const Color darkGreen = Color(0xFF0B5A2A);
const Color textDark = Color(0xFF30313D);
const Color textGrey = Color(0xFF60636F);
const Color pageBg = Color(0xFFFCFCFA);
const Color lightGreen = Color(0xFFEFF4EA);
const Color dangerRed = Color(0xFFB42318);

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  bool loading = false;

  Future<void> logoutAdmin() async {
    setState(() => loading = true);

    await Supabase.instance.client.auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget adminOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: lightGreen,
              child: Icon(icon, color: darkGreen, size: 25),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: textGrey,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.grey.shade500,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminEmail =
        Supabase.instance.client.auth.currentUser?.email ?? 'Admin';

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 390,
            height: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 34, 26, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Admin Panel',
                    style: TextStyle(
                      color: darkGreen,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    adminEmail,
                    style: const TextStyle(
                      color: textGrey,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 32),
                  adminOption(
                    icon: Icons.storefront_outlined,
                    title: 'Marketplace Approval',
                    subtitle: 'Approve or reject products and stay hosting.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminMarketplaceApprovalPage(),
                        ),
                      );
                    },
                  ),
                  adminOption(
                    icon: Icons.verified_user_outlined,
                    title: 'Vault Approval',
                    subtitle: 'Approve or reject submitted vault content.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminVaultApprovalPage(),
                        ),
                      );
                    },
                  ),
                  adminOption(
                    icon: Icons.groups_2_outlined,
                    title: 'User Management',
                    subtitle: 'View community posts and delete if needed.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminUserManagementPage(),
                        ),
                      );
                    },
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: loading ? null : logoutAdmin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: darkGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Logout',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminVaultApprovalPage extends StatefulWidget {
  const AdminVaultApprovalPage({super.key});

  @override
  State<AdminVaultApprovalPage> createState() => _AdminVaultApprovalPageState();
}

class _AdminVaultApprovalPageState extends State<AdminVaultApprovalPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool loading = true;
  bool actionLoading = false;

  List<Map<String, dynamic>> submissions = [];
  Map<String, Map<String, dynamic>> profiles = {};

  @override
  void initState() {
    super.initState();
    fetchSubmissions();
  }

  String safeText(dynamic value, String fallback) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? fallback : text;
  }

  String typeLabel(String type) {
    if (type == 'language') return 'Language Word';
    if (type == 'cultural_archive') return 'Cultural Archive';
    if (type == 'living_wisdom') return 'Living Wisdom';
    if (type == 'ethnic_cookbook') return 'Ethnic Cookbook';
    return type;
  }

  IconData typeIcon(String type) {
    if (type == 'language') return Icons.translate_rounded;
    if (type == 'cultural_archive') return Icons.museum_outlined;
    if (type == 'living_wisdom') return Icons.auto_stories_outlined;
    if (type == 'ethnic_cookbook') return Icons.restaurant_menu_rounded;
    return Icons.center_focus_strong_outlined;
  }

  Future<void> fetchSubmissions() async {
    try {
      setState(() => loading = true);

      final data = await supabase
          .from('vault_submissions')
          .select()
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      final list = List<Map<String, dynamic>>.from(data);

      final userIds = list
          .map((item) => item['user_id']?.toString())
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toSet()
          .toList();

      final Map<String, Map<String, dynamic>> profileMap = {};

      if (userIds.isNotEmpty) {
        final profileData = await supabase
            .from('profiles')
            .select('id, name, email, phone, community')
            .inFilter('id', userIds);

        for (final profile in List<Map<String, dynamic>>.from(profileData)) {
          profileMap[profile['id'].toString()] = profile;
        }
      }

      if (!mounted) return;

      setState(() {
        submissions = list;
        profiles = profileMap;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      _snack('Failed to load submissions: $e');
    }
  }

  Future<void> updateSubmission(String id, String status) async {
    try {
      setState(() => actionLoading = true);

      await supabase.from('vault_submissions').update({
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);

      if (!mounted) return;

      _snack(
        status == 'approved'
            ? 'Vault submission approved'
            : 'Vault submission rejected',
      );

      await fetchSubmissions();

      if (!mounted) return;
      setState(() => actionLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => actionLoading = false);
      _snack('Action failed: $e');
    }
  }

  String submitterName(Map<String, dynamic> item) {
    final id = item['user_id']?.toString();
    if (id == null) return 'Unknown User';
    return profiles[id]?['name']?.toString() ?? 'Unknown User';
  }

  String submitterEmail(Map<String, dynamic> item) {
    final id = item['user_id']?.toString();
    if (id == null) return 'No email';
    return profiles[id]?['email']?.toString() ?? 'No email';
  }

  Widget submissionCard(Map<String, dynamic> item) {
    final id = item['id']?.toString();
    final contentType = safeText(item['content_type'], '');
    final community = safeText(item['community'], 'Unknown');
    final title = contentType == 'language'
        ? safeText(item['word'], 'Language Word')
        : safeText(item['title'], 'Untitled Submission');

    final details = {
      'Submitted by': submitterName(item),
      'Email': submitterEmail(item),
      'Content Type': typeLabel(contentType),
      'Community': community,
      'Category': item['category'],
      'Short Description': item['description'],
      'Full Content': item['full_content'],
      'Word': item['word'],
      'Bangla Meaning': item['bangla_meaning'],
      'English Meaning': item['english_meaning'],
      'Language Note': item['language_note'],
      'Ingredients': item['ingredients'],
      'Preparation': item['preparation'],
      'Cultural Value': item['cultural_value'],
    };

    return _AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitleRow(
            icon: typeIcon(contentType),
            title: title,
            subtitle: '${typeLabel(contentType)} • $community',
          ),
          _NetworkImageFull(url: item['image_url']?.toString()),
          const SizedBox(height: 10),
          for (final entry in details.entries)
            _InfoRow(label: entry.key, value: entry.value),
          const SizedBox(height: 16),
          if (id != null)
            _ActionButtons(
              loading: actionLoading,
              approveColor: darkGreen,
              rejectColor: dangerRed,
              onApprove: () => updateSubmission(id, 'approved'),
              onReject: () => updateSubmission(id, 'rejected'),
            ),
        ],
      ),
    );
  }

  Widget bodySection() {
    if (loading) return const _LoadingView();

    if (submissions.isEmpty) {
      return const _EmptyView(
        icon: Icons.verified_outlined,
        title: 'No Pending Vault Submission',
        subtitle:
            'When users submit Language, Cultural Archive, Living Wisdom, or Cookbook content, it will appear here.',
      );
    }

    return Expanded(
      child: RefreshIndicator(
        color: darkGreen,
        onRefresh: fetchSubmissions,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
          children: [
            Text(
              '${submissions.length} pending vault submission',
              style: const TextStyle(
                color: textDark,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            for (final item in submissions) submissionCard(item),
          ],
        ),
      ),
    );
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AdminScaffold(
      title: 'Vault Approval',
      onRefresh: fetchSubmissions,
      child: bodySection(),
    );
  }
}

class AdminMarketplaceApprovalPage extends StatefulWidget {
  const AdminMarketplaceApprovalPage({super.key});

  @override
  State<AdminMarketplaceApprovalPage> createState() =>
      _AdminMarketplaceApprovalPageState();
}

class _AdminMarketplaceApprovalPageState
    extends State<AdminMarketplaceApprovalPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool loading = true;
  bool actionLoading = false;

  List<Map<String, dynamic>> requests = [];
  Map<String, Map<String, dynamic>> profiles = {};

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  String safeText(dynamic value, String fallback) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? fallback : text;
  }

  String formatPrice(dynamic price) {
    if (price == null) return '0';
    final text = price.toString();
    return text.endsWith('.00') ? text.replaceAll('.00', '') : text;
  }

  Future<void> fetchRequests() async {
    try {
      setState(() => loading = true);

      final productData = await supabase
          .from('products')
          .select()
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      final stayData = await supabase
          .from('stays')
          .select()
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      final products = List<Map<String, dynamic>>.from(productData);
      final stays = List<Map<String, dynamic>>.from(stayData);

      final merged = [
        for (final product in products)
          {
            'type': 'product',
            'id': product['id'],
            'owner_id': product['artisan_id'],
            'title': safeText(product['name'], 'No name'),
            'image_url': product['image_url'],
            'meta':
                '${safeText(product['category'], 'Product')} • ৳ ${formatPrice(product['price'])}',
            'extra': '',
            'description': product['description'],
            'created_at': product['created_at'],
          },
        for (final stay in stays)
          {
            'type': 'stay',
            'id': stay['id'],
            'owner_id': stay['host_id'],
            'title': safeText(stay['title'], 'Community Stay'),
            'image_url': stay['image_url'],
            'meta':
                '${safeText(stay['location'], 'Unknown')} • ৳ ${formatPrice(stay['price_per_night'])}/night',
            'extra':
                'Guests: ${safeText(stay['guest_capacity'], '0')} • Phone: ${safeText(stay['contact_phone'], 'No phone')}',
            'description': stay['description'],
            'community': stay['community'],
            'created_at': stay['created_at'],
          },
      ];

      merged.sort((a, b) {
        final aDate = DateTime.tryParse(a['created_at']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = DateTime.tryParse(b['created_at']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

      final ownerIds = merged
          .map((item) => item['owner_id']?.toString())
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toSet()
          .toList();

      final Map<String, Map<String, dynamic>> profileMap = {};

      if (ownerIds.isNotEmpty) {
        final profileData = await supabase
            .from('profiles')
            .select('id, name, email, phone, community')
            .inFilter('id', ownerIds);

        for (final profile in List<Map<String, dynamic>>.from(profileData)) {
          profileMap[profile['id'].toString()] = profile;
        }
      }

      if (!mounted) return;

      setState(() {
        requests = merged;
        profiles = profileMap;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      _snack('Failed to load requests: $e');
    }
  }

  Future<void> updateStatus(Map<String, dynamic> item, String status) async {
    try {
      setState(() => actionLoading = true);

      final type = item['type']?.toString();
      final id = item['id']?.toString();

      if (id == null) return;

      if (type == 'product') {
        await supabase.from('products').update({
          'status': status,
          'reviewed_by': supabase.auth.currentUser?.id,
          'reviewed_at': DateTime.now().toIso8601String(),
        }).eq('id', id);
      } else {
        await supabase.from('stays').update({'status': status}).eq('id', id);
      }

      if (!mounted) return;

      _snack(
        status == 'approved'
            ? '${type == 'product' ? 'Product' : 'Stay hosting'} approved'
            : '${type == 'product' ? 'Product' : 'Stay hosting'} rejected',
      );

      await fetchRequests();

      if (!mounted) return;
      setState(() => actionLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => actionLoading = false);
      _snack('Action failed: $e');
    }
  }

  String ownerLine(Map<String, dynamic> item) {
    final ownerId = item['owner_id']?.toString();

    if (ownerId == null) {
      return safeText(item['community'], 'Unknown');
    }

    final profile = profiles[ownerId];

    if (profile == null) {
      return 'Unknown User';
    }

    return '${safeText(profile['name'], 'Unknown User')} • ${safeText(profile['community'], 'Unknown Community')}';
  }

  Widget requestCard(Map<String, dynamic> item) {
    final type = item['type']?.toString() ?? 'product';
    final isProduct = type == 'product';
    final extra = item['extra']?.toString().trim() ?? '';
    final description = item['description']?.toString().trim() ?? '';

    return _AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _NetworkImageBox(
                url: item['image_url']?.toString(),
                icon: isProduct
                    ? Icons.image_not_supported_outlined
                    : Icons.home_work_outlined,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TypeBadge(
                      icon: isProduct
                          ? Icons.storefront_outlined
                          : Icons.home_work_outlined,
                      label: isProduct ? 'Product' : 'Stay Hosting',
                    ),
                    const SizedBox(height: 7),
                    Text(
                      safeText(item['title'], 'No title'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      safeText(item['meta'], 'No details'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: darkGreen,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      ownerLine(item),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textGrey,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (extra.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SmallText(extra),
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 8),
            _SmallText(description),
          ],
          const SizedBox(height: 14),
          _ActionButtons(
            loading: actionLoading,
            approveColor: darkGreen,
            rejectColor: dangerRed,
            onApprove: () => updateStatus(item, 'approved'),
            onReject: () => updateStatus(item, 'rejected'),
          ),
        ],
      ),
    );
  }

  Widget bodySection() {
    if (loading) return const _LoadingView();

    if (requests.isEmpty) {
      return const _EmptyView(
        icon: Icons.check_circle_outline_rounded,
        title: 'No Pending Requests',
        subtitle: 'Products and stay hosting requests will appear here together.',
      );
    }

    return Expanded(
      child: RefreshIndicator(
        color: darkGreen,
        onRefresh: fetchRequests,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
          children: [
            Text(
              '${requests.length} pending marketplace request',
              style: const TextStyle(
                color: textDark,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            for (final item in requests) requestCard(item),
          ],
        ),
      ),
    );
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AdminScaffold(
      title: 'Marketplace Approval',
      onRefresh: fetchRequests,
      child: bodySection(),
    );
  }
}

class AdminUserManagementPage extends StatefulWidget {
  const AdminUserManagementPage({super.key});

  @override
  State<AdminUserManagementPage> createState() =>
      _AdminUserManagementPageState();
}

class _AdminUserManagementPageState extends State<AdminUserManagementPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool loading = true;
  bool deleting = false;

  List<Map<String, dynamic>> posts = [];
  Map<String, Map<String, dynamic>> profiles = {};

  @override
  void initState() {
    super.initState();
    fetchPosts();
  }

  String safeText(dynamic value, String fallback) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? fallback : text;
  }

  Future<void> fetchPosts() async {
    try {
      setState(() => loading = true);

      final data = await supabase
          .from('community_posts')
          .select(
            'id, user_id, community, content, image_url, image_path, created_at',
          )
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
            .select('id, name, email, community, avatar_url')
            .inFilter('id', userIds);

        for (final profile in List<Map<String, dynamic>>.from(profileData)) {
          profileMap[profile['id'].toString()] = profile;
        }
      }

      if (!mounted) return;

      setState(() {
        posts = postList;
        profiles = profileMap;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      _snack('Failed to load posts: $e');
    }
  }

  String postUserName(Map<String, dynamic> post) {
    final id = post['user_id']?.toString();

    if (id == null) {
      return 'Unknown User';
    }

    return profiles[id]?['name']?.toString() ?? 'Unknown User';
  }

  String postUserCommunity(Map<String, dynamic> post) {
    final id = post['user_id']?.toString();

    if (id == null) {
      return safeText(post['community'], 'Community');
    }

    return profiles[id]?['community']?.toString() ??
        safeText(post['community'], 'Community');
  }

  String postUserAvatar(Map<String, dynamic> post) {
    final id = post['user_id']?.toString();

    if (id == null) {
      return '';
    }

    return profiles[id]?['avatar_url']?.toString() ?? '';
  }

  Future<void> deletePost(Map<String, dynamic> post) async {
    final postId = post['id']?.toString();
    final imagePath = post['image_path']?.toString();

    if (postId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Delete Post?'),
          content: const Text('This post will be deleted permanently.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: dangerRed,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      setState(() => deleting = true);

      if (imagePath != null && imagePath.isNotEmpty) {
        await supabase.storage.from('community-post-images').remove([
          imagePath,
        ]);
      }

      await supabase.from('community_posts').delete().eq('id', postId);

      if (!mounted) return;

      _snack('Post deleted');

      await fetchPosts();

      if (!mounted) return;
      setState(() => deleting = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => deleting = false);
      _snack('Delete failed: $e');
    }
  }

  Widget postCard(Map<String, dynamic> post) {
    final content = safeText(post['content'], '');

    return _AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitleRow(
            icon: Icons.person,
            imageUrl: postUserAvatar(post),
            title: postUserName(post),
            subtitle:
                '${postUserCommunity(post)} • ${safeText(post['community'], 'Community')} post',
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              content,
              style: const TextStyle(
                color: textDark,
                fontSize: 14,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          _NetworkImageFull(url: post['image_url']?.toString()),
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            width: double.infinity,
            child: OutlinedButton(
              onPressed: deleting ? null : () => deletePost(post),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: dangerRed, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text(
                'Delete Post',
                style: TextStyle(
                  color: dangerRed,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget bodySection() {
    if (loading) return const _LoadingView();

    if (posts.isEmpty) {
      return const _EmptyView(
        icon: Icons.forum_outlined,
        title: 'No Community Posts',
        subtitle:
            'When users post in communities, posts will appear here for moderation.',
      );
    }

    return Expanded(
      child: RefreshIndicator(
        color: darkGreen,
        onRefresh: fetchPosts,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
          children: [
            Text(
              '${posts.length} community posts',
              style: const TextStyle(
                color: textDark,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            for (final post in posts) postCard(post),
          ],
        ),
      ),
    );
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AdminScaffold(
      title: 'User Management',
      onRefresh: fetchPosts,
      child: bodySection(),
    );
  }
}

class _AdminScaffold extends StatelessWidget {
  final String title;
  final Future<void> Function() onRefresh;
  final Widget child;

  const _AdminScaffold({
    required this.title,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 390,
            height: double.infinity,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 34, 26, 0),
                  child: Row(
                    children: [
                      _SquareIconButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: darkGreen,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                      ),
                      _SquareIconButton(
                        icon: Icons.refresh_rounded,
                        onTap: onRefresh,
                      ),
                    ],
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SquareIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: lightGreen,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: darkGreen,
          size: 24,
        ),
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  final Widget child;

  const _AdminCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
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
      child: child,
    );
  }
}

class _CardTitleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? imageUrl;

  const _CardTitleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _AvatarCircle(
          icon: icon,
          imageUrl: imageUrl,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: darkGreen,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AvatarCircle extends StatelessWidget {
  final IconData icon;
  final String? imageUrl;

  const _AvatarCircle({
    required this.icon,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();

    if (url == null || url.isEmpty) {
      return CircleAvatar(
        radius: 23,
        backgroundColor: lightGreen,
        child: Icon(
          icon,
          color: darkGreen,
          size: 24,
        ),
      );
    }

    return ClipOval(
      child: Image.network(
        url,
        height: 46,
        width: 46,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return CircleAvatar(
            radius: 23,
            backgroundColor: lightGreen,
            child: Icon(
              icon,
              color: darkGreen,
              size: 24,
            ),
          );
        },
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TypeBadge({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: darkGreen, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: darkGreen,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final dynamic value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final text = value?.toString().trim();

    if (text == null || text.isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                color: darkGreen,
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                height: 1.45,
              ),
            ),
            TextSpan(
              text: text,
              style: const TextStyle(
                color: textDark,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallText extends StatelessWidget {
  final String text;

  const _SmallText(this.text);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: textGrey,
          fontSize: 12.5,
          height: 1.35,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _NetworkImageBox extends StatelessWidget {
  final String? url;
  final IconData icon;

  const _NetworkImageBox({
    required this.url,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = url?.trim();

    if (imageUrl == null || imageUrl.isEmpty) {
      return _ImageFallback(icon: icon, size: 90);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        imageUrl,
        height: 90,
        width: 90,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return const _ImageFallback(
            icon: Icons.broken_image_outlined,
            size: 90,
          );
        },
      ),
    );
  }
}

class _NetworkImageFull extends StatelessWidget {
  final String? url;

  const _NetworkImageFull({required this.url});

  @override
  Widget build(BuildContext context) {
    final imageUrl = url?.trim();

    if (imageUrl == null || imageUrl.isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          imageUrl,
          height: 170,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return const _ImageFallback(
              icon: Icons.broken_image_outlined,
              size: double.infinity,
              height: 150,
            );
          },
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  final IconData icon;
  final double size;
  final double? height;

  const _ImageFallback({
    required this.icon,
    required this.size,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height ?? size,
      width: size,
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        icon,
        color: darkGreen,
        size: 34,
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final bool loading;
  final Color approveColor;
  final Color rejectColor;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _ActionButtons({
    required this.loading,
    required this.approveColor,
    required this.rejectColor,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: ElevatedButton(
              onPressed: loading ? null : onApprove,
              style: ElevatedButton.styleFrom(
                backgroundColor: approveColor,
                disabledBackgroundColor: approveColor.withOpacity(0.5),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text(
                'Approve',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 44,
            child: OutlinedButton(
              onPressed: loading ? null : onReject,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: rejectColor, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: Text(
                'Reject',
                style: TextStyle(
                  color: rejectColor,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Expanded(
      child: Center(
        child: CircularProgressIndicator(color: darkGreen),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyView({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 34),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: darkGreen, size: 54),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: textGrey,
                  fontSize: 13.5,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}